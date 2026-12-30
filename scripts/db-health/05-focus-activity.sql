-- 05 · ARE PEOPLE FOCUSING?
-- Real people's focus time per day. App Review's three made-up partners are left out.
-- Only paired people's days reach the database, so solo users never show here.
-- Good: this is about use, not health. An empty stretch means nobody paired finished a session.
select day_key as day, count(*) as people, sum(sessions) as sessions,
       round(sum(focus_ms) / 3600000.0, 1) as focus_hours,
       count(*) filter (where goal_hit) as reached_their_goal,
       max(updated_at) as last_update
from public.daily_stats
where owner_kind = 'user' and owner_id <> all (public.review_partner_ids())
group by day_key order by day_key desc limit 60;
