-- supabase/migrations/000_all_in_one_setup.sql
-- One-shot setup script for Supabase SQL Editor.
-- This combines schema, RLS, storage bucket/policies, seed data, triggers, functions, and indexes.

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =========================
-- Core schema
-- =========================

CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_analyzed_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS public.streak_state (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  current_streak INTEGER NOT NULL DEFAULT 0,
  longest_streak INTEGER NOT NULL DEFAULT 0,
  freeze_count INTEGER NOT NULL DEFAULT 3 CHECK (freeze_count >= 0 AND freeze_count <= 7),
  last_gym_date DATE,
  streak_start DATE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id)
);

CREATE TABLE IF NOT EXISTS public.daily_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  log_date DATE NOT NULL,
  workout_complete BOOLEAN NOT NULL DEFAULT FALSE,
  freeze_used BOOLEAN NOT NULL DEFAULT FALSE,
  walk_done BOOLEAN NOT NULL DEFAULT FALSE,
  diet_logged BOOLEAN NOT NULL DEFAULT FALSE,
  mood_score SMALLINT CHECK (mood_score BETWEEN 1 AND 5),
  energy_score SMALLINT CHECK (energy_score BETWEEN 1 AND 5),
  notes TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, log_date),
  CHECK (NOT (workout_complete AND freeze_used))
);

CREATE TABLE IF NOT EXISTS public.workout_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  session_date DATE NOT NULL,
  session_type TEXT NOT NULL CHECK (session_type IN ('upper_a', 'upper_b', 'upper_c', 'lower_a', 'lower_b', 'lower_c')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  duration_mins SMALLINT,
  notes TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.exercise_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES public.workout_sessions(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  exercise_name TEXT NOT NULL,
  set_number SMALLINT NOT NULL,
  reps SMALLINT,
  weight_kg NUMERIC(5, 2),
  rpe SMALLINT CHECK (rpe BETWEEN 1 AND 10),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.exercise_program (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_type TEXT NOT NULL CHECK (session_type IN ('upper_a', 'upper_b', 'upper_c', 'lower_a', 'lower_b', 'lower_c')),
  exercise_name TEXT NOT NULL,
  target_sets SMALLINT NOT NULL,
  target_reps TEXT NOT NULL,
  rest_seconds SMALLINT,
  notes TEXT NOT NULL DEFAULT '',
  sort_order SMALLINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.progress_photos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  photo_date DATE NOT NULL,
  storage_path TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.milestone_awards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  milestone_type TEXT NOT NULL,
  awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, milestone_type)
);

-- Required before seeding, because the seed uses ON CONFLICT(session_type, sort_order).
CREATE UNIQUE INDEX IF NOT EXISTS idx_exercise_program_session_type
  ON public.exercise_program(session_type, sort_order);

-- =========================
-- RLS enablement
-- =========================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.streak_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workout_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_program ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.progress_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.milestone_awards ENABLE ROW LEVEL SECURITY;

-- =========================
-- Public schema policies
-- =========================

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'users' AND policyname = 'users_select_own') THEN
    CREATE POLICY users_select_own ON public.users FOR SELECT TO authenticated USING (auth.uid() = id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'users' AND policyname = 'users_insert_own') THEN
    CREATE POLICY users_insert_own ON public.users FOR INSERT TO authenticated WITH CHECK (auth.uid() = id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'users' AND policyname = 'users_update_own') THEN
    CREATE POLICY users_update_own ON public.users FOR UPDATE TO authenticated USING (auth.uid() = id) WITH CHECK (auth.uid() = id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'users' AND policyname = 'users_delete_own') THEN
    CREATE POLICY users_delete_own ON public.users FOR DELETE TO authenticated USING (auth.uid() = id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'streak_state' AND policyname = 'streak_state_select_own') THEN
    CREATE POLICY streak_state_select_own ON public.streak_state FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'streak_state' AND policyname = 'streak_state_insert_own') THEN
    CREATE POLICY streak_state_insert_own ON public.streak_state FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'streak_state' AND policyname = 'streak_state_update_own') THEN
    CREATE POLICY streak_state_update_own ON public.streak_state FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'streak_state' AND policyname = 'streak_state_delete_own') THEN
    CREATE POLICY streak_state_delete_own ON public.streak_state FOR DELETE TO authenticated USING (auth.uid() = user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'daily_logs' AND policyname = 'daily_logs_select_own') THEN
    CREATE POLICY daily_logs_select_own ON public.daily_logs FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'daily_logs' AND policyname = 'daily_logs_insert_own') THEN
    CREATE POLICY daily_logs_insert_own ON public.daily_logs FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'daily_logs' AND policyname = 'daily_logs_update_own') THEN
    CREATE POLICY daily_logs_update_own ON public.daily_logs FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'daily_logs' AND policyname = 'daily_logs_delete_own') THEN
    CREATE POLICY daily_logs_delete_own ON public.daily_logs FOR DELETE TO authenticated USING (auth.uid() = user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'workout_sessions' AND policyname = 'workout_sessions_select_own') THEN
    CREATE POLICY workout_sessions_select_own ON public.workout_sessions FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'workout_sessions' AND policyname = 'workout_sessions_insert_own') THEN
    CREATE POLICY workout_sessions_insert_own ON public.workout_sessions FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'workout_sessions' AND policyname = 'workout_sessions_update_own') THEN
    CREATE POLICY workout_sessions_update_own ON public.workout_sessions FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'workout_sessions' AND policyname = 'workout_sessions_delete_own') THEN
    CREATE POLICY workout_sessions_delete_own ON public.workout_sessions FOR DELETE TO authenticated USING (auth.uid() = user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'exercise_logs' AND policyname = 'exercise_logs_select_own') THEN
    CREATE POLICY exercise_logs_select_own ON public.exercise_logs FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'exercise_logs' AND policyname = 'exercise_logs_insert_own') THEN
    CREATE POLICY exercise_logs_insert_own ON public.exercise_logs FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'exercise_logs' AND policyname = 'exercise_logs_update_own') THEN
    CREATE POLICY exercise_logs_update_own ON public.exercise_logs FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'exercise_logs' AND policyname = 'exercise_logs_delete_own') THEN
    CREATE POLICY exercise_logs_delete_own ON public.exercise_logs FOR DELETE TO authenticated USING (auth.uid() = user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'exercise_program' AND policyname = 'exercise_program_select_authenticated') THEN
    CREATE POLICY exercise_program_select_authenticated ON public.exercise_program FOR SELECT TO authenticated USING (TRUE);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'progress_photos' AND policyname = 'progress_photos_select_own') THEN
    CREATE POLICY progress_photos_select_own ON public.progress_photos FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'progress_photos' AND policyname = 'progress_photos_insert_own') THEN
    CREATE POLICY progress_photos_insert_own ON public.progress_photos FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'progress_photos' AND policyname = 'progress_photos_update_own') THEN
    CREATE POLICY progress_photos_update_own ON public.progress_photos FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'progress_photos' AND policyname = 'progress_photos_delete_own') THEN
    CREATE POLICY progress_photos_delete_own ON public.progress_photos FOR DELETE TO authenticated USING (auth.uid() = user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'milestone_awards' AND policyname = 'milestone_awards_select_own') THEN
    CREATE POLICY milestone_awards_select_own ON public.milestone_awards FOR SELECT TO authenticated USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'milestone_awards' AND policyname = 'milestone_awards_insert_own') THEN
    CREATE POLICY milestone_awards_insert_own ON public.milestone_awards FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
  END IF;
END $$;

-- =========================
-- Storage bucket + policies
-- =========================

INSERT INTO storage.buckets (id, name, public)
SELECT 'progress-photos', 'progress-photos', false
WHERE NOT EXISTS (
  SELECT 1
  FROM storage.buckets
  WHERE id = 'progress-photos'
);

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'storage_progress_photos_insert_own') THEN
    CREATE POLICY storage_progress_photos_insert_own
      ON storage.objects FOR INSERT TO authenticated
      WITH CHECK (
        bucket_id = 'progress-photos'
        AND auth.uid()::text = (storage.foldername(name))[1]
      );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'storage_progress_photos_select_own') THEN
    CREATE POLICY storage_progress_photos_select_own
      ON storage.objects FOR SELECT TO authenticated
      USING (
        bucket_id = 'progress-photos'
        AND auth.uid()::text = (storage.foldername(name))[1]
      );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'storage_progress_photos_update_own') THEN
    CREATE POLICY storage_progress_photos_update_own
      ON storage.objects FOR UPDATE TO authenticated
      USING (
        bucket_id = 'progress-photos'
        AND auth.uid()::text = (storage.foldername(name))[1]
      )
      WITH CHECK (
        bucket_id = 'progress-photos'
        AND auth.uid()::text = (storage.foldername(name))[1]
      );
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'storage_progress_photos_delete_own') THEN
    CREATE POLICY storage_progress_photos_delete_own
      ON storage.objects FOR DELETE TO authenticated
      USING (
        bucket_id = 'progress-photos'
        AND auth.uid()::text = (storage.foldername(name))[1]
      );
  END IF;
END $$;

-- =========================
-- Auth trigger bootstrap
-- =========================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (id, display_name)
  VALUES (
    NEW.id,
    COALESCE(
      NEW.raw_user_meta_data->>'full_name',
      NEW.raw_user_meta_data->>'name',
      ''
    )
  )
  ON CONFLICT (id) DO UPDATE
  SET
    display_name = EXCLUDED.display_name,
    updated_at = NOW();

  INSERT INTO public.streak_state (user_id, current_streak, longest_streak, freeze_count)
  VALUES (NEW.id, 0, 0, 3)
  ON CONFLICT (user_id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- =========================
-- Streak RPC functions
-- =========================

CREATE OR REPLACE FUNCTION public.complete_gym_workout(
  p_user_id UUID,
  p_log_date DATE
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_streak_state public.streak_state%ROWTYPE;
  v_new_streak INTEGER;
  v_freeze_bonus INTEGER := 0;
  v_milestone_hit TEXT := NULL;
  v_freeze_count_after INTEGER;
  v_already_complete BOOLEAN := FALSE;
  v_existing_freeze_used BOOLEAN := FALSE;
BEGIN
  SELECT workout_complete, freeze_used
  INTO v_already_complete, v_existing_freeze_used
  FROM public.daily_logs
  WHERE user_id = p_user_id
    AND log_date = p_log_date
  FOR UPDATE;

  IF COALESCE(v_already_complete, FALSE) THEN
    SELECT *
    INTO v_streak_state
    FROM public.streak_state
    WHERE user_id = p_user_id;

    RETURN json_build_object(
      'new_streak', COALESCE(v_streak_state.current_streak, 0),
      'freeze_count', COALESCE(v_streak_state.freeze_count, 3),
      'milestone', NULL
    );
  END IF;

  SELECT *
  INTO v_streak_state
  FROM public.streak_state
  WHERE user_id = p_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    INSERT INTO public.streak_state (user_id, current_streak, longest_streak, freeze_count, streak_start, last_gym_date)
    VALUES (p_user_id, 0, 0, 3, p_log_date, NULL)
    ON CONFLICT (user_id) DO NOTHING;

    SELECT *
    INTO v_streak_state
    FROM public.streak_state
    WHERE user_id = p_user_id
    FOR UPDATE;
  END IF;

  v_new_streak := COALESCE(v_streak_state.current_streak, 0) + 1;

  IF v_new_streak IN (15, 20, 40, 60) THEN
    v_freeze_bonus := 2;
  END IF;

  IF v_new_streak IN (7, 15, 20, 30, 40, 50, 60, 75) THEN
    v_milestone_hit := 'streak_' || v_new_streak::TEXT;
  END IF;

  v_freeze_count_after := LEAST(
    COALESCE(v_streak_state.freeze_count, 3)
    + v_freeze_bonus
    + CASE WHEN COALESCE(v_existing_freeze_used, FALSE) THEN 1 ELSE 0 END,
    7
  );

  UPDATE public.streak_state
  SET
    current_streak = v_new_streak,
    longest_streak = GREATEST(longest_streak, v_new_streak),
    freeze_count = v_freeze_count_after,
    last_gym_date = p_log_date,
    streak_start = COALESCE(streak_start, p_log_date),
    updated_at = NOW()
  WHERE user_id = p_user_id;

  IF v_milestone_hit IS NOT NULL THEN
    INSERT INTO public.milestone_awards (user_id, milestone_type)
    VALUES (p_user_id, v_milestone_hit)
    ON CONFLICT (user_id, milestone_type) DO NOTHING;
  END IF;

  INSERT INTO public.daily_logs (user_id, log_date, workout_complete, freeze_used, updated_at)
  VALUES (p_user_id, p_log_date, TRUE, FALSE, NOW())
  ON CONFLICT (user_id, log_date)
  DO UPDATE SET
    workout_complete = TRUE,
    freeze_used = FALSE,
    updated_at = NOW();

  RETURN json_build_object(
    'new_streak', v_new_streak,
    'freeze_count', v_freeze_count_after,
    'milestone', v_milestone_hit
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.consume_freeze(
  p_user_id UUID,
  p_missed_date DATE
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_freeze_count INTEGER;
  v_workout_complete BOOLEAN := FALSE;
BEGIN
  IF EXTRACT(DOW FROM p_missed_date) = 0 THEN
    RETURN json_build_object('success', false, 'reason', 'sunday_rest_day');
  END IF;

  SELECT workout_complete
  INTO v_workout_complete
  FROM public.daily_logs
  WHERE user_id = p_user_id
    AND log_date = p_missed_date;

  IF COALESCE(v_workout_complete, FALSE) THEN
    RETURN json_build_object('success', false, 'reason', 'workout_already_completed');
  END IF;

  SELECT freeze_count
  INTO v_freeze_count
  FROM public.streak_state
  WHERE user_id = p_user_id
  FOR UPDATE;

  IF COALESCE(v_freeze_count, 0) <= 0 THEN
    RETURN json_build_object('success', false, 'reason', 'no_freezes_remaining');
  END IF;

  UPDATE public.streak_state
  SET
    freeze_count = freeze_count - 1,
    updated_at = NOW()
  WHERE user_id = p_user_id;

  INSERT INTO public.daily_logs (user_id, log_date, workout_complete, freeze_used, updated_at)
  VALUES (p_user_id, p_missed_date, FALSE, TRUE, NOW())
  ON CONFLICT (user_id, log_date)
  DO UPDATE SET
    freeze_used = TRUE,
    updated_at = NOW();

  RETURN json_build_object(
    'success', true,
    'freeze_count_remaining', v_freeze_count - 1
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.reset_streak(
  p_user_id UUID,
  p_new_start_date DATE
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.streak_state
  SET
    current_streak = 0,
    streak_start = p_new_start_date,
    last_gym_date = NULL,
    updated_at = NOW()
  WHERE user_id = p_user_id;

  RETURN json_build_object('success', true, 'new_streak', 0);
END;
$$;

-- =========================
-- Program seed
-- =========================

INSERT INTO public.exercise_program (
  session_type,
  exercise_name,
  target_sets,
  target_reps,
  rest_seconds,
  notes,
  sort_order
)
VALUES
  ('upper_a', 'Incline Barbell Press', 4, '6-8', 180, '', 1),
  ('upper_a', 'Flat Dumbbell Press', 3, '8-10', 120, '', 2),
  ('upper_a', 'Cable Fly (low to high)', 3, '12-15', 60, '', 3),
  ('upper_a', 'Lateral Raises', 4, '15-20', 45, '', 4),
  ('upper_a', 'Overhead Tricep Extension', 3, '10-12', 60, '', 5),
  ('upper_a', 'Tricep Pushdown', 3, '12-15', 60, '', 6),

  ('upper_b', 'Conventional Deadlift', 4, '4-6', 240, '', 1),
  ('upper_b', 'Barbell Row', 4, '8-10', 120, '', 2),
  ('upper_b', 'Lat Pulldown', 3, '10-12', 90, '', 3),
  ('upper_b', 'Incline Dumbbell Curl', 3, '10-12', 60, '', 4),
  ('upper_b', 'Hammer Curl', 3, '12-15', 60, '', 5),
  ('upper_b', 'Face Pulls', 3, '15-20', 45, '', 6),

  ('upper_c', 'Seated DB Shoulder Press', 4, '8-10', 120, '', 1),
  ('upper_c', 'Flat Barbell Bench Press', 3, '8-10', 120, '', 2),
  ('upper_c', 'Lateral Raises', 4, '15-20', 45, '', 3),
  ('upper_c', 'Pec Deck / Cable Fly', 3, '12-15', 60, '', 4),
  ('upper_c', 'Skull Crushers', 3, '10-12', 90, '', 5),
  ('upper_c', 'Cable Pushdown', 3, '15-15', 60, '', 6),

  ('lower_a', 'Back Squat', 4, '6-8', 240, '', 1),
  ('lower_a', 'Romanian Deadlift', 3, '10-12', 120, '', 2),
  ('lower_a', 'Leg Press', 3, '12-15', 90, '', 3),
  ('lower_a', 'Lying Leg Curl', 3, '12-15', 60, '', 4),
  ('lower_a', 'Standing Calf Raise', 4, '15-20', 45, '', 5),
  ('lower_a', 'Plank', 3, '60s hold', 30, '', 6),

  ('lower_b', 'Romanian Deadlift (heavy)', 4, '6-8', 240, '', 1),
  ('lower_b', 'Bulgarian Split Squat', 3, '10ea', 120, '', 2),
  ('lower_b', 'Lying Leg Curl (slow)', 4, '12-15', 60, '', 3),
  ('lower_b', 'Hip Thrust', 3, '12', 90, '', 4),
  ('lower_b', 'Seated Calf Raise', 4, '15-20', 30, '', 5),
  ('lower_b', 'Cable Crunch', 3, '15-20', 30, '', 6),

  ('lower_c', 'Back Squat (moderate)', 4, '8-10', 180, '', 1),
  ('lower_c', 'Hip Thrust (heavy)', 4, '8-10', 120, '', 2),
  ('lower_c', 'Leg Press (wide)', 3, '12-15', 90, '', 3),
  ('lower_c', 'Nordic Curl / Lying Curl', 3, '8-10', 90, '', 4),
  ('lower_c', 'Standing Calf Raise', 3, '20-25', 30, '', 5),
  ('lower_c', 'Reverse Crunch', 3, '15', 30, '', 6)
ON CONFLICT (session_type, sort_order)
DO UPDATE SET
  exercise_name = EXCLUDED.exercise_name,
  target_sets = EXCLUDED.target_sets,
  target_reps = EXCLUDED.target_reps,
  rest_seconds = EXCLUDED.rest_seconds,
  notes = EXCLUDED.notes;

-- =========================
-- Non-unique indexes
-- =========================

CREATE INDEX IF NOT EXISTS idx_streak_state_user_id ON public.streak_state(user_id);
CREATE INDEX IF NOT EXISTS idx_daily_logs_user_id ON public.daily_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_daily_logs_user_date ON public.daily_logs(user_id, log_date DESC);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_user_id ON public.workout_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_user_date ON public.workout_sessions(user_id, session_date DESC);
CREATE INDEX IF NOT EXISTS idx_exercise_logs_user ON public.exercise_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_exercise_logs_session ON public.exercise_logs(session_id);
CREATE INDEX IF NOT EXISTS idx_progress_photos_user_id ON public.progress_photos(user_id);
CREATE INDEX IF NOT EXISTS idx_progress_photos_user_date ON public.progress_photos(user_id, photo_date DESC);
CREATE INDEX IF NOT EXISTS idx_milestone_awards_user ON public.milestone_awards(user_id);

COMMIT;
