-- ==============================================================================
-- Migration: 20260920000001_5_rename_grammar_progress.sql
-- Description: Reconciles local migration history with live rename of
--              public.grammar_progress_entries -> public.grammar_progress.
-- ==============================================================================

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'grammar_progress_entries'
    ) AND NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'grammar_progress'
    ) THEN
        ALTER TABLE public.grammar_progress_entries RENAME TO grammar_progress;
    END IF;
END $$;
