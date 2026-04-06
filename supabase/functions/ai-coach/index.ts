// supabase/functions/ai-coach/index.ts

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.3";

const GEMINI_API_URL =
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-lite:generateContent";

const DEV_HARDCODED_RESPONSE =
  "Based on your last 7 days: Your consistency is building. You've hit 5 out of 6 sessions. Focus area this week: posterior chain on Lower B days. Your energy scores trend higher on days you log within 2 hours of waking. Keep the walk habit — it's your best mood stabilizer. Recommendation: add 2.5kg to your Romanian Deadlift this week.";

const jsonHeaders = {
  "Content-Type": "application/json",
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

type UserRateLimitMeta = {
  date: string;
  count: number;
};

function getTodayUtcDate(): string {
  return new Date().toISOString().slice(0, 10);
}

function parseRateLimitMeta(input: unknown): UserRateLimitMeta | null {
  if (!input || typeof input !== "object") {
    return null;
  }
  const obj = input as Record<string, unknown>;
  if (typeof obj.date !== "string" || typeof obj.count !== "number") {
    return null;
  }
  return { date: obj.date, count: obj.count };
}

serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: jsonHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: jsonHeaders,
    });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const authHeader = req.headers.get("Authorization");

    if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey || !authHeader) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: jsonHeaders,
      });
    }

    const supabaseClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const adminClient = createClient(supabaseUrl, supabaseServiceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const {
      data: { user },
      error: authError,
    } = await supabaseClient.auth.getUser();

    if (authError || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: jsonHeaders,
      });
    }

    const today = getTodayUtcDate();
    const rateLimitMeta = parseRateLimitMeta(
      (user.app_metadata as Record<string, unknown> | undefined)?.ai_coach_rate_limit,
    );
    const existingCount = rateLimitMeta?.date === today ? rateLimitMeta.count : 0;

    if (existingCount >= 3) {
      return new Response(
        JSON.stringify({
          error: "rate_limited",
          message: "Daily AI coach limit reached (3/day). Try again tomorrow.",
        }),
        { status: 429, headers: jsonHeaders },
      );
    }

    const nextLimitMeta: UserRateLimitMeta = { date: today, count: existingCount + 1 };
    const { error: rateLimitError } = await adminClient.auth.admin.updateUserById(user.id, {
      app_metadata: {
        ...(user.app_metadata ?? {}),
        ai_coach_rate_limit: nextLimitMeta,
      },
    });

    if (rateLimitError) {
      throw rateLimitError;
    }

    const { data: profile, error: profileError } = await supabaseClient
      .from("users")
      .select("last_analyzed_at")
      .eq("id", user.id)
      .single();

    if (profileError) {
      throw profileError;
    }

    if (profile?.last_analyzed_at) {
      const lastAnalysis = new Date(profile.last_analyzed_at);
      const ageMs = Date.now() - lastAnalysis.getTime();
      const ageDays = ageMs / (1000 * 60 * 60 * 24);

      if (ageDays < 7) {
        return new Response(
          JSON.stringify({
            cached: true,
            last_analyzed_at: profile.last_analyzed_at,
            message: `Analysis is up to date. Check back in ${Math.ceil(7 - ageDays)} day(s).`,
          }),
          { status: 200, headers: jsonHeaders },
        );
      }
    }

    const { count: dailyLogCount, error: countError } = await supabaseClient
      .from("daily_logs")
      .select("*", { count: "exact", head: true })
      .eq("user_id", user.id);

    if (countError) {
      throw countError;
    }

    if ((dailyLogCount ?? 0) < 7) {
      return new Response(
        JSON.stringify({
          error: "not_enough_data",
          days_logged: dailyLogCount ?? 0,
          days_required: 7,
        }),
        { status: 422, headers: jsonHeaders },
      );
    }

    const [{ data: logs, error: logsError }, { data: streakData, error: streakError }, { data: recentSessions, error: sessionsError }] =
      await Promise.all([
        supabaseClient
          .from("daily_logs")
          .select("log_date, workout_complete, freeze_used, walk_done, diet_logged, mood_score, energy_score")
          .eq("user_id", user.id)
          .order("log_date", { ascending: false })
          .limit(30),
        supabaseClient
          .from("streak_state")
          .select("current_streak, longest_streak, freeze_count")
          .eq("user_id", user.id)
          .single(),
        supabaseClient
          .from("workout_sessions")
          .select("session_date, session_type, duration_mins")
          .eq("user_id", user.id)
          .order("session_date", { ascending: false })
          .limit(14),
      ]);

    if (logsError) throw logsError;
    if (streakError) throw streakError;
    if (sessionsError) throw sessionsError;

    const totalLogs = logs?.length ?? 0;
    const gymDays = logs?.filter((l) => l.workout_complete).length ?? 0;
    const walkDays = logs?.filter((l) => l.walk_done).length ?? 0;
    const avgMood =
      totalLogs > 0
        ? (logs?.reduce((sum, l) => sum + (l.mood_score ?? 3), 0) ?? 0) / totalLogs
        : 3;
    const avgEnergy =
      totalLogs > 0
        ? (logs?.reduce((sum, l) => sum + (l.energy_score ?? 3), 0) ?? 0) / totalLogs
        : 3;

    const prompt = `You are a personal fitness coach analyzing a user's GrindOS data.

User stats (last 30 days):
- Current streak: ${streakData?.current_streak ?? 0} days
- Longest streak ever: ${streakData?.longest_streak ?? 0} days
- Freeze crystals remaining: ${streakData?.freeze_count ?? 0}
- Gym sessions completed: ${gymDays}/${Math.max(totalLogs, 1)} logged days
- Outdoor walks: ${walkDays}/${Math.max(totalLogs, 1)} logged days
- Average mood: ${avgMood.toFixed(1)}/5
- Average energy: ${avgEnergy.toFixed(1)}/5
- Recent sessions: ${recentSessions?.map((s) => s.session_type).join(", ") || "none"}

Provide a 4-6 sentence personalized analysis. Be specific and data-driven.
Identify one strength, one area to improve, and one specific action for this week.
Tone: direct, motivating, like a knowledgeable coach who respects the athlete's intelligence.
Keep it under 150 words.`;

    let analysis = DEV_HARDCODED_RESPONSE;
    const devMode = Deno.env.get("DEV_MODE") === "true";

    if (!devMode) {
      const geminiKey = Deno.env.get("GEMINI_API_KEY");
      if (!geminiKey) {
        throw new Error("GEMINI_API_KEY is not configured");
      }

      const geminiResponse = await fetch(`${GEMINI_API_URL}?key=${encodeURIComponent(geminiKey)}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.7,
            maxOutputTokens: 200,
          },
        }),
      });

      if (!geminiResponse.ok) {
        const errText = await geminiResponse.text();
        throw new Error(`Gemini API error (${geminiResponse.status}): ${errText}`);
      }

      const geminiData = await geminiResponse.json();
      const generated =
        geminiData?.candidates?.[0]?.content?.parts?.[0]?.text;

      if (typeof generated === "string" && generated.trim().length > 0) {
        analysis = generated.trim();
      }
    }

    const { error: updateAnalysisError } = await supabaseClient
      .from("users")
      .update({ last_analyzed_at: new Date().toISOString() })
      .eq("id", user.id);

    if (updateAnalysisError) {
      throw updateAnalysisError;
    }

    return new Response(
      JSON.stringify({
        cached: false,
        analysis,
        calls_today: nextLimitMeta.count,
        calls_remaining_today: Math.max(0, 3 - nextLimitMeta.count),
      }),
      { status: 200, headers: jsonHeaders },
    );
  } catch (error) {
    console.error("ai-coach error", error);
    return new Response(JSON.stringify({ error: "Internal server error" }), {
      status: 500,
      headers: jsonHeaders,
    });
  }
});
