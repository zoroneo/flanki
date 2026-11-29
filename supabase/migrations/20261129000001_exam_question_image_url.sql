-- ==============================================================================
-- FLANKI SUPABASE MIGRATION: 009 - EXAM QUESTION IMAGE URL
-- Description: Add nullable image_url column to public.exam_questions for TOEIC
--              Part 1 photos and Part 3/4/7 graphic/table references.
-- Rollback:    ALTER TABLE public.exam_questions DROP COLUMN IF EXISTS image_url;
-- Created At:  2026-11-29
-- ==============================================================================

ALTER TABLE public.exam_questions
    ADD COLUMN IF NOT EXISTS image_url TEXT;
