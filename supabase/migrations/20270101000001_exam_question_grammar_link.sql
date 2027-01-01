-- ==============================================================================
-- FLANKI SUPABASE MIGRATION: EXAM QUESTION GRAMMAR LINK
-- Description: Add nullable grammar_unit_id and grammar_lesson_id columns to
--              public.exam_questions so wrong answers can recommend the exact
--              Grammar micro-lesson to review.
-- Rollback:    DROP INDEX IF EXISTS public.idx_exam_questions_grammar_unit;
--              ALTER TABLE public.exam_questions
--                  DROP COLUMN IF EXISTS grammar_lesson_id,
--                  DROP COLUMN IF EXISTS grammar_unit_id;
-- Created At:  2027-01-01
-- ==============================================================================

ALTER TABLE public.exam_questions
    ADD COLUMN IF NOT EXISTS grammar_unit_id TEXT,
    ADD COLUMN IF NOT EXISTS grammar_lesson_id TEXT;

CREATE INDEX IF NOT EXISTS idx_exam_questions_grammar_unit
    ON public.exam_questions (grammar_unit_id)
    WHERE grammar_unit_id IS NOT NULL;
