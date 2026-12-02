-- ==============================================================================
-- FLANKI SUPABASE DATABASE MIGRATION: PUBLIC VOCAB LIBRARY
-- Description: Public read-only vocabulary decks & cards extracted from ETS
--              exams so any user can browse and clone into personal SRS decks.
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.public_decks (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    category TEXT NOT NULL DEFAULT 'toeic_vocab',
    band TEXT NOT NULL,
    order_index INT NOT NULL DEFAULT 0,
    card_count INT NOT NULL DEFAULT 0,
    version INT NOT NULL DEFAULT 1,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.public_cards (
    id TEXT PRIMARY KEY,
    deck_id TEXT NOT NULL REFERENCES public.public_decks(id) ON DELETE CASCADE,
    order_index INT NOT NULL DEFAULT 0,
    front TEXT NOT NULL,
    back TEXT NOT NULL,
    hint TEXT,
    tags TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_public_decks_published_band
    ON public.public_decks (is_published, band, order_index);

CREATE INDEX IF NOT EXISTS idx_public_cards_deck_order
    ON public.public_cards (deck_id, order_index);

ALTER TABLE public.public_decks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.public_cards ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public decks are readable by all" ON public.public_decks;
CREATE POLICY "Public decks are readable by all"
    ON public.public_decks FOR SELECT
    TO anon, authenticated
    USING (is_published = TRUE);

DROP POLICY IF EXISTS "Public cards of published decks are readable by all" ON public.public_cards;
CREATE POLICY "Public cards of published decks are readable by all"
    ON public.public_cards FOR SELECT
    TO anon, authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.public_decks d
            WHERE d.id = deck_id AND d.is_published = TRUE
        )
    );
