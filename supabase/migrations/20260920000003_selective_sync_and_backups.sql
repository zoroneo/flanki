-- ==============================================================================
-- Migration: 20260920000003_selective_sync_and_backups.sql
-- Description: Adds is_sync_enabled to decks, creates flanki_backups storage bucket,
--              and adds get_cloud_storage_stats RPC function.
-- ==============================================================================

-- 1. Add is_sync_enabled column to public.decks
ALTER TABLE public.decks
ADD COLUMN IF NOT EXISTS is_sync_enabled BOOLEAN DEFAULT true;

-- Note: sync_pull_deltas & sync_push_mutations are defined in 20261202000001_sync_p0_fixes.sql.

-- 2. Create flanki_backups storage bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'flanki_backups',
  'flanki_backups',
  false,
  104857600, -- 100MB maximum snapshot size
  ARRAY['application/zip', 'application/octet-stream', 'application/x-zip-compressed']
)
ON CONFLICT (id) DO NOTHING;

-- RLS policies for flanki_backups bucket
CREATE POLICY "Users can upload their own backups"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'flanki_backups'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Users can view and download their own backups"
ON storage.objects FOR SELECT
TO authenticated
USING (
  bucket_id = 'flanki_backups'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Users can delete their own backups"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'flanki_backups'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- 3. RPC function: get_cloud_storage_stats
CREATE OR REPLACE FUNCTION public.get_cloud_storage_stats()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_deck_count INT := 0;
  v_card_count INT := 0;
  v_revlog_count INT := 0;
  v_grammar_count INT := 0;
  v_media_count INT := 0;
  v_media_bytes BIGINT := 0;
  v_backup_count INT := 0;
  v_backup_bytes BIGINT := 0;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT COUNT(*) INTO v_deck_count FROM public.decks WHERE user_id = v_user_id AND is_deleted = false;
  SELECT COUNT(*) INTO v_card_count FROM public.cards WHERE user_id = v_user_id AND is_deleted = false;
  SELECT COUNT(*) INTO v_revlog_count FROM public.review_logs WHERE user_id = v_user_id;
  SELECT COUNT(*) INTO v_grammar_count FROM public.grammar_progress WHERE user_id = v_user_id AND is_deleted = false;

  SELECT COUNT(*), COALESCE(SUM(size_bytes), 0)
  INTO v_media_count, v_media_bytes
  FROM public.user_media
  WHERE user_id = v_user_id AND is_deleted = false;

  -- Count backup files in storage
  SELECT COUNT(*), COALESCE(SUM(COALESCE((metadata->>'size')::bigint, 0)), 0)
  INTO v_backup_count, v_backup_bytes
  FROM storage.objects
  WHERE bucket_id = 'flanki_backups'
    AND (storage.foldername(name))[1] = v_user_id::text;

  RETURN jsonb_build_object(
    'deck_count', v_deck_count,
    'card_count', v_card_count,
    'review_log_count', v_revlog_count,
    'grammar_progress_count', v_grammar_count,
    'media_count', v_media_count,
    'media_bytes', v_media_bytes,
    'backup_count', v_backup_count,
    'backup_bytes', v_backup_bytes
  );
END;
$$;
