-- ==============================================================================
-- FLANKI SUPABASE DATABASE MIGRATION: SYNC P2 OPTIMIZATIONS & SECURITY
-- Description:
--   1. Field-group HLC columns on public.cards (content_updated_at_hlc, scheduling_updated_at_hlc).
--   2. public.user_settings table + RLS for cross-device study settings & FSRS weights sync.
--   3. Private bucket flanki_user_media (public = FALSE) with owner-only RLS policies.
--   4. Add exam_submissions, wrong_question_notebook, user_settings to supabase_realtime.
--   5. Update sync_push_mutations & sync_pull_deltas for field-level card merge and user_settings.
-- ==============================================================================

-- 1. Field-group HLC columns on public.cards
ALTER TABLE public.cards
    ADD COLUMN IF NOT EXISTS content_updated_at_hlc VARCHAR(64) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS scheduling_updated_at_hlc VARCHAR(64) NOT NULL DEFAULT '';

UPDATE public.cards SET content_updated_at_hlc = updated_at_hlc WHERE content_updated_at_hlc = '';
UPDATE public.cards SET scheduling_updated_at_hlc = updated_at_hlc WHERE scheduling_updated_at_hlc = '';

-- 2. User Settings table + RLS
CREATE TABLE IF NOT EXISTS public.user_settings (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    settings_json JSONB NOT NULL DEFAULT '{}'::JSONB,
    updated_at_hlc VARCHAR(64) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public' AND tablename = 'user_settings' AND policyname = 'User Isolation for User Settings'
    ) THEN
        CREATE POLICY "User Isolation for User Settings" ON public.user_settings
            FOR ALL TO authenticated
            USING ((select auth.uid()) = user_id)
            WITH CHECK ((select auth.uid()) = user_id);
    END IF;
END $$;

-- 3. Private storage bucket for user flashcard media
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'flanki_user_media',
    'flanki_user_media',
    FALSE,
    52428800,
    ARRAY['image/jpeg','image/png','image/gif','image/webp','image/svg+xml','audio/mpeg','audio/mp3','audio/wav','audio/ogg','audio/m4a','application/octet-stream']
)
ON CONFLICT (id) DO UPDATE SET
    public = FALSE,
    file_size_limit = 52428800;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'Users read own private media'
    ) THEN
        CREATE POLICY "Users read own private media" ON storage.objects
            FOR SELECT TO authenticated
            USING (
                bucket_id = 'flanki_user_media' AND
                (storage.foldername(name))[1] = (select auth.uid())::TEXT
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'Users upload own private media'
    ) THEN
        CREATE POLICY "Users upload own private media" ON storage.objects
            FOR INSERT TO authenticated
            WITH CHECK (
                bucket_id = 'flanki_user_media' AND
                (storage.foldername(name))[1] = (select auth.uid())::TEXT
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'Users update own private media'
    ) THEN
        CREATE POLICY "Users update own private media" ON storage.objects
            FOR UPDATE TO authenticated
            USING (
                bucket_id = 'flanki_user_media' AND
                (storage.foldername(name))[1] = (select auth.uid())::TEXT
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'Users delete own private media'
    ) THEN
        CREATE POLICY "Users delete own private media" ON storage.objects
            FOR DELETE TO authenticated
            USING (
                bucket_id = 'flanki_user_media' AND
                (storage.foldername(name))[1] = (select auth.uid())::TEXT
            );
    END IF;
END $$;

-- 4. Realtime publication additions
ALTER TABLE IF EXISTS public.exam_submissions REPLICA IDENTITY FULL;
ALTER TABLE IF EXISTS public.wrong_question_notebook REPLICA IDENTITY FULL;
ALTER TABLE IF EXISTS public.user_settings REPLICA IDENTITY FULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'exam_submissions'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.exam_submissions;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'wrong_question_notebook'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.wrong_question_notebook;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'user_settings'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.user_settings;
    END IF;
END $$;

-- 5. Update sync_push_mutations (field-group card merge + user_settings)
CREATE OR REPLACE FUNCTION public.sync_push_mutations(mutations jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
    current_user_id UUID := auth.uid();
    mutation JSONB;
    entity_type TEXT;
    op TEXT;
    payload JSONB;
    item_hlc VARCHAR(64);
    v_content_hlc VARCHAR(64);
    v_sched_hlc VARCHAR(64);
    is_del BOOLEAN;
    processed_count INT := 0;
    rejected_count INT := 0;
    ack_ids JSONB := '[]'::JSONB;
BEGIN
    IF current_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to push mutations' USING ERRCODE = '42501';
    END IF;

    FOR mutation IN SELECT * FROM jsonb_array_elements(mutations)
    LOOP
        entity_type := mutation->>'entity_type';
        op := mutation->>'op';
        payload := mutation->'payload';
        item_hlc := mutation->>'hlc';
        is_del := (op = 'DELETE') OR COALESCE((mutation->>'is_deleted')::BOOLEAN, FALSE);

        IF entity_type IS NULL OR payload IS NULL OR item_hlc IS NULL THEN
            rejected_count := rejected_count + 1;
            CONTINUE;
        END IF;

        IF entity_type = 'deck' THEN
            IF is_del THEN
                UPDATE public.decks
                SET is_deleted = TRUE,
                    updated_at_hlc = item_hlc,
                    updated_at = NOW()
                WHERE id = payload->>'id'
                  AND user_id = current_user_id
                  AND item_hlc > updated_at_hlc;

                UPDATE public.cards
                SET is_deleted = TRUE,
                    updated_at_hlc = item_hlc,
                    updated_at = NOW()
                WHERE deck_id = payload->>'id'
                  AND user_id = current_user_id
                  AND item_hlc > updated_at_hlc;
            ELSE
                INSERT INTO public.decks (
                    id, user_id, title, description, due_count, new_count, total_count,
                    last_studied, updated_at_hlc, is_deleted, created_at, updated_at,
                    is_sync_enabled
                ) VALUES (
                    payload->>'id',
                    current_user_id,
                    COALESCE(payload->>'title', 'Untitled Deck'),
                    COALESCE(payload->>'description', ''),
                    COALESCE((payload->>'due_count')::INT, 0),
                    COALESCE((payload->>'new_count')::INT, 0),
                    COALESCE((payload->>'total_count')::INT, 0),
                    (payload->>'last_studied')::TIMESTAMPTZ,
                    item_hlc,
                    FALSE,
                    COALESCE((payload->>'created_at')::TIMESTAMPTZ, NOW()),
                    NOW(),
                    COALESCE((payload->>'is_sync_enabled')::BOOLEAN, TRUE)
                )
                ON CONFLICT (id, user_id) DO UPDATE SET
                    title = EXCLUDED.title,
                    description = EXCLUDED.description,
                    due_count = EXCLUDED.due_count,
                    new_count = EXCLUDED.new_count,
                    total_count = EXCLUDED.total_count,
                    last_studied = EXCLUDED.last_studied,
                    updated_at_hlc = EXCLUDED.updated_at_hlc,
                    is_deleted = EXCLUDED.is_deleted,
                    is_sync_enabled = EXCLUDED.is_sync_enabled,
                    updated_at = NOW()
                WHERE EXCLUDED.updated_at_hlc > public.decks.updated_at_hlc;
            END IF;

        ELSIF entity_type = 'card' THEN
            IF is_del THEN
                UPDATE public.cards
                SET is_deleted = TRUE,
                    updated_at_hlc = item_hlc,
                    updated_at = NOW()
                WHERE id = payload->>'id'
                  AND user_id = current_user_id
                  AND item_hlc > updated_at_hlc;
            ELSE
                v_content_hlc := COALESCE(NULLIF(payload->>'content_updated_at_hlc', ''), item_hlc);
                v_sched_hlc := COALESCE(NULLIF(payload->>'scheduling_updated_at_hlc', ''), item_hlc);

                INSERT INTO public.cards (
                    id, user_id, deck_id, front, back, hint, note_type, flag,
                    is_suspended, is_buried, tags, interval_days, stability, difficulty,
                    reps, lapses, due, last_studied, updated_at_hlc,
                    content_updated_at_hlc, scheduling_updated_at_hlc,
                    is_deleted, created_at, updated_at
                ) VALUES (
                    payload->>'id',
                    current_user_id,
                    payload->>'deck_id',
                    COALESCE(payload->>'front', ''),
                    COALESCE(payload->>'back', ''),
                    payload->>'hint',
                    COALESCE(payload->>'note_type', 'basic'),
                    COALESCE((payload->>'flag')::INT, 0),
                    COALESCE((payload->>'is_suspended')::BOOLEAN, FALSE),
                    COALESCE((payload->>'is_buried')::BOOLEAN, FALSE),
                    COALESCE(payload->>'tags', ''),
                    COALESCE((payload->>'interval_days')::INT, 0),
                    COALESCE((payload->>'stability')::REAL, 0.0),
                    COALESCE((payload->>'difficulty')::REAL, 0.0),
                    COALESCE((payload->>'reps')::INT, 0),
                    COALESCE((payload->>'lapses')::INT, 0),
                    (payload->>'due')::TIMESTAMPTZ,
                    (payload->>'last_studied')::TIMESTAMPTZ,
                    item_hlc,
                    v_content_hlc,
                    v_sched_hlc,
                    FALSE,
                    COALESCE((payload->>'created_at')::TIMESTAMPTZ, NOW()),
                    NOW()
                )
                ON CONFLICT (id, user_id) DO UPDATE SET
                    deck_id = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.deck_id ELSE public.cards.deck_id END,
                    front = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.front ELSE public.cards.front END,
                    back = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.back ELSE public.cards.back END,
                    hint = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.hint ELSE public.cards.hint END,
                    note_type = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.note_type ELSE public.cards.note_type END,
                    flag = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.flag ELSE public.cards.flag END,
                    tags = CASE WHEN EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc THEN EXCLUDED.tags ELSE public.cards.tags END,
                    content_updated_at_hlc = GREATEST(public.cards.content_updated_at_hlc, EXCLUDED.content_updated_at_hlc),
                    is_suspended = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.is_suspended ELSE public.cards.is_suspended END,
                    is_buried = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.is_buried ELSE public.cards.is_buried END,
                    interval_days = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.interval_days ELSE public.cards.interval_days END,
                    stability = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.stability ELSE public.cards.stability END,
                    difficulty = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.difficulty ELSE public.cards.difficulty END,
                    reps = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.reps ELSE public.cards.reps END,
                    lapses = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.lapses ELSE public.cards.lapses END,
                    due = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.due ELSE public.cards.due END,
                    last_studied = CASE WHEN EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc THEN EXCLUDED.last_studied ELSE public.cards.last_studied END,
                    scheduling_updated_at_hlc = GREATEST(public.cards.scheduling_updated_at_hlc, EXCLUDED.scheduling_updated_at_hlc),
                    updated_at_hlc = GREATEST(public.cards.updated_at_hlc, EXCLUDED.updated_at_hlc),
                    is_deleted = CASE WHEN EXCLUDED.updated_at_hlc > public.cards.updated_at_hlc THEN EXCLUDED.is_deleted ELSE public.cards.is_deleted END,
                    updated_at = NOW()
                WHERE EXCLUDED.content_updated_at_hlc > public.cards.content_updated_at_hlc
                   OR EXCLUDED.scheduling_updated_at_hlc > public.cards.scheduling_updated_at_hlc
                   OR EXCLUDED.updated_at_hlc > public.cards.updated_at_hlc;
            END IF;

        ELSIF entity_type = 'review_log' THEN
            INSERT INTO public.review_logs (
                user_id, card_id, rating, review_time, scheduled_days,
                elapsed_days, client_log_id, created_at
            ) VALUES (
                current_user_id,
                payload->>'card_id',
                (payload->>'rating')::INT,
                (payload->>'review_time')::TIMESTAMPTZ,
                COALESCE((payload->>'scheduled_days')::INT, 0),
                COALESCE((payload->>'elapsed_days')::INT, 0),
                COALESCE(NULLIF(payload->>'client_log_id', ''), mutation->>'id'),
                NOW()
            )
            ON CONFLICT (user_id, client_log_id) DO NOTHING;

        ELSIF entity_type = 'grammar_progress' THEN
            INSERT INTO public.grammar_progress (
                user_id, unit_id, exercise_id, stability, difficulty, due,
                last_studied, reps, lapses, state, is_ghost, is_completed,
                last_user_answer, updated_at_hlc, is_deleted, updated_at
            ) VALUES (
                current_user_id,
                payload->>'unit_id',
                payload->>'exercise_id',
                COALESCE((payload->>'stability')::REAL, 0.0),
                COALESCE((payload->>'difficulty')::REAL, 0.0),
                (payload->>'due')::TIMESTAMPTZ,
                (payload->>'last_studied')::TIMESTAMPTZ,
                COALESCE((payload->>'reps')::INT, 0),
                COALESCE((payload->>'lapses')::INT, 0),
                COALESCE((payload->>'state')::INT, 0),
                COALESCE((payload->>'is_ghost')::BOOLEAN, FALSE),
                COALESCE((payload->>'is_completed')::BOOLEAN, FALSE),
                payload->>'last_user_answer',
                item_hlc,
                COALESCE((mutation->>'is_deleted')::BOOLEAN, FALSE),
                NOW()
            )
            ON CONFLICT (user_id, unit_id, exercise_id) DO UPDATE SET
                stability = EXCLUDED.stability,
                difficulty = EXCLUDED.difficulty,
                due = EXCLUDED.due,
                last_studied = EXCLUDED.last_studied,
                reps = EXCLUDED.reps,
                lapses = EXCLUDED.lapses,
                state = EXCLUDED.state,
                is_ghost = EXCLUDED.is_ghost,
                is_completed = EXCLUDED.is_completed,
                last_user_answer = EXCLUDED.last_user_answer,
                updated_at_hlc = EXCLUDED.updated_at_hlc,
                is_deleted = EXCLUDED.is_deleted,
                updated_at = NOW()
            WHERE EXCLUDED.updated_at_hlc > public.grammar_progress.updated_at_hlc;

        ELSIF entity_type = 'exam_submission' THEN
            INSERT INTO public.exam_submissions (
                id, user_id, exam_id, score, total_correct, total_questions,
                duration_seconds, answers_json, submitted_at, updated_at_hlc,
                is_deleted, created_at
            ) VALUES (
                payload->>'id',
                current_user_id,
                payload->>'exam_id',
                COALESCE((payload->>'score')::INT, 0),
                COALESCE((payload->>'total_correct')::INT, 0),
                COALESCE((payload->>'total_questions')::INT, 0),
                COALESCE((payload->>'duration_seconds')::INT, 0),
                COALESCE(payload->'answers_json', '{}'::JSONB),
                COALESCE((payload->>'submitted_at')::TIMESTAMPTZ, NOW()),
                item_hlc,
                COALESCE((mutation->>'is_deleted')::BOOLEAN, FALSE),
                NOW()
            )
            ON CONFLICT (id, user_id) DO UPDATE SET
                score = EXCLUDED.score,
                total_correct = EXCLUDED.total_correct,
                total_questions = EXCLUDED.total_questions,
                duration_seconds = EXCLUDED.duration_seconds,
                answers_json = EXCLUDED.answers_json,
                submitted_at = EXCLUDED.submitted_at,
                updated_at_hlc = EXCLUDED.updated_at_hlc,
                is_deleted = EXCLUDED.is_deleted
            WHERE EXCLUDED.updated_at_hlc > public.exam_submissions.updated_at_hlc;

        ELSIF entity_type = 'wrong_question' THEN
            IF EXISTS (SELECT 1 FROM public.wrong_question_notebook WHERE id = payload->>'id' AND user_id = current_user_id) THEN
                UPDATE public.wrong_question_notebook SET
                    status = COALESCE(payload->>'status', status),
                    notes = COALESCE(payload->>'notes', notes),
                    user_answer = COALESCE(payload->>'user_answer', user_answer),
                    explanation = COALESCE(payload->>'explanation', explanation),
                    updated_at_hlc = item_hlc,
                    is_deleted = COALESCE((mutation->>'is_deleted')::BOOLEAN, is_deleted),
                    updated_at = NOW()
                WHERE id = payload->>'id' AND user_id = current_user_id
                  AND item_hlc > updated_at_hlc;
            ELSE
                IF payload->>'exam_id' IS NOT NULL AND payload->>'question_id' IS NOT NULL THEN
                    INSERT INTO public.wrong_question_notebook (
                        id, user_id, exam_id, question_id, user_answer, explanation,
                        notes, status, updated_at_hlc, is_deleted, created_at, updated_at
                    ) VALUES (
                        payload->>'id',
                        current_user_id,
                        payload->>'exam_id',
                        payload->>'question_id',
                        COALESCE(payload->>'user_answer', ''),
                        COALESCE(payload->>'explanation', ''),
                        COALESCE(payload->>'notes', ''),
                        COALESCE(payload->>'status', 'new'),
                        item_hlc,
                        COALESCE((mutation->>'is_deleted')::BOOLEAN, FALSE),
                        COALESCE((payload->>'created_at')::TIMESTAMPTZ, NOW()),
                        NOW()
                    )
                    ON CONFLICT (id, user_id) DO UPDATE SET
                        status = EXCLUDED.status,
                        notes = EXCLUDED.notes,
                        user_answer = EXCLUDED.user_answer,
                        explanation = EXCLUDED.explanation,
                        updated_at_hlc = EXCLUDED.updated_at_hlc,
                        is_deleted = EXCLUDED.is_deleted
                    WHERE EXCLUDED.updated_at_hlc > public.wrong_question_notebook.updated_at_hlc;
                ELSE
                    rejected_count := rejected_count + 1;
                    CONTINUE;
                END IF;
            END IF;

        ELSIF entity_type = 'user_media' THEN
            INSERT INTO public.user_media (
                user_id, filename, hash_sha256, size_bytes, mime_type,
                updated_at_hlc, is_deleted, created_at, updated_at
            ) VALUES (
                current_user_id,
                payload->>'filename',
                COALESCE(payload->>'hash_sha256', ''),
                COALESCE((payload->>'size_bytes')::BIGINT, 0),
                COALESCE(payload->>'mime_type', 'application/octet-stream'),
                item_hlc,
                COALESCE((mutation->>'is_deleted')::BOOLEAN, FALSE),
                COALESCE((payload->>'created_at')::TIMESTAMPTZ, NOW()),
                NOW()
            )
            ON CONFLICT (user_id, filename) DO UPDATE SET
                hash_sha256 = EXCLUDED.hash_sha256,
                size_bytes = EXCLUDED.size_bytes,
                mime_type = EXCLUDED.mime_type,
                updated_at_hlc = EXCLUDED.updated_at_hlc,
                is_deleted = EXCLUDED.is_deleted,
                updated_at = NOW()
            WHERE EXCLUDED.updated_at_hlc > public.user_media.updated_at_hlc;

        ELSIF entity_type = 'user_settings' THEN
            INSERT INTO public.user_settings (
                user_id, settings_json, updated_at_hlc, updated_at
            ) VALUES (
                current_user_id,
                COALESCE(payload->'settings_json', payload, '{}'::JSONB),
                item_hlc,
                NOW()
            )
            ON CONFLICT (user_id) DO UPDATE SET
                settings_json = EXCLUDED.settings_json,
                updated_at_hlc = EXCLUDED.updated_at_hlc,
                updated_at = NOW()
            WHERE EXCLUDED.updated_at_hlc > public.user_settings.updated_at_hlc;

        ELSE
            rejected_count := rejected_count + 1;
            CONTINUE;
        END IF;

        processed_count := processed_count + 1;
        ack_ids := ack_ids || jsonb_build_array(mutation->>'id');
    END LOOP;

    RETURN jsonb_build_object(
        'processed_count', processed_count,
        'rejected_count', rejected_count,
        'ack_ids', ack_ids,
        'server_timestamp', NOW()
    );
END;
$function$;

REVOKE EXECUTE ON FUNCTION public.sync_push_mutations(JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_push_mutations(JSONB) TO authenticated;

-- 6. Update sync_pull_deltas (includes user_settings)
CREATE OR REPLACE FUNCTION public.sync_pull_deltas(
    cursors jsonb,
    batch_limit integer DEFAULT 500
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
    current_user_id UUID := auth.uid();
    deck_cursor TEXT := COALESCE(cursors->>'deck', '');
    card_cursor TEXT := COALESCE(cursors->>'card', '');
    grammar_cursor TEXT := COALESCE(cursors->>'grammar_progress', '');
    revlog_id_cursor BIGINT := CASE
        WHEN COALESCE(cursors->>'review_log', '') ~ '^[0-9]+$'
            THEN (cursors->>'review_log')::BIGINT
        ELSE 0
    END;
    exam_cursor TEXT := COALESCE(cursors->>'exam_submission', '');
    wrong_cursor TEXT := COALESCE(cursors->>'wrong_question', '');
    media_cursor TEXT := COALESCE(cursors->>'user_media', '');
    settings_cursor TEXT := COALESCE(cursors->>'user_settings', '');

    decks_data JSONB := '[]'::JSONB;
    cards_data JSONB := '[]'::JSONB;
    grammar_data JSONB := '[]'::JSONB;
    revlogs_data JSONB := '[]'::JSONB;
    exams_data JSONB := '[]'::JSONB;
    wrongs_data JSONB := '[]'::JSONB;
    media_data JSONB := '[]'::JSONB;
    settings_data JSONB := '[]'::JSONB;
BEGIN
    IF current_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to pull deltas' USING ERRCODE = '42501';
    END IF;

    IF batch_limit > 1000 THEN
        batch_limit := 1000;
    ELSIF batch_limit < 1 THEN
        batch_limit := 100;
    END IF;

    SELECT COALESCE(jsonb_agg(to_jsonb(d)), '[]'::JSONB)
    INTO decks_data
    FROM (
        SELECT * FROM public.decks
        WHERE user_id = current_user_id AND updated_at_hlc > deck_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) d;

    SELECT COALESCE(jsonb_agg(to_jsonb(c)), '[]'::JSONB)
    INTO cards_data
    FROM (
        SELECT * FROM public.cards
        WHERE user_id = current_user_id AND updated_at_hlc > card_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) c;

    SELECT COALESCE(jsonb_agg(to_jsonb(r)), '[]'::JSONB)
    INTO revlogs_data
    FROM (
        SELECT * FROM public.review_logs
        WHERE user_id = current_user_id AND id > revlog_id_cursor
        ORDER BY id ASC
        LIMIT batch_limit
    ) r;

    SELECT COALESCE(jsonb_agg(to_jsonb(g)), '[]'::JSONB)
    INTO grammar_data
    FROM (
        SELECT * FROM public.grammar_progress
        WHERE user_id = current_user_id AND updated_at_hlc > grammar_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) g;

    SELECT COALESCE(jsonb_agg(to_jsonb(e)), '[]'::JSONB)
    INTO exams_data
    FROM (
        SELECT * FROM public.exam_submissions
        WHERE user_id = current_user_id AND updated_at_hlc > exam_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) e;

    SELECT COALESCE(jsonb_agg(to_jsonb(w)), '[]'::JSONB)
    INTO wrongs_data
    FROM (
        SELECT * FROM public.wrong_question_notebook
        WHERE user_id = current_user_id AND updated_at_hlc > wrong_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) w;

    SELECT COALESCE(jsonb_agg(to_jsonb(m)), '[]'::JSONB)
    INTO media_data
    FROM (
        SELECT * FROM public.user_media
        WHERE user_id = current_user_id AND updated_at_hlc > media_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) m;

    SELECT COALESCE(jsonb_agg(to_jsonb(s)), '[]'::JSONB)
    INTO settings_data
    FROM (
        SELECT * FROM public.user_settings
        WHERE user_id = current_user_id AND updated_at_hlc > settings_cursor
        ORDER BY updated_at_hlc ASC
        LIMIT batch_limit
    ) s;

    RETURN jsonb_build_object(
        'decks', decks_data,
        'cards', cards_data,
        'grammar_progress', grammar_data,
        'review_logs', revlogs_data,
        'exam_submissions', exams_data,
        'wrong_questions', wrongs_data,
        'user_media', media_data,
        'user_settings', settings_data,
        'server_timestamp', NOW()
    );
END;
$function$;

REVOKE EXECUTE ON FUNCTION public.sync_pull_deltas(JSONB, INT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_pull_deltas(JSONB, INT) TO authenticated;
