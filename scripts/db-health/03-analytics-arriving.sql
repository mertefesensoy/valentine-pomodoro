-- 03 · ARE ANALYTICS ARRIVING?
-- Each normal app launch sends one anonymous report of how fast it opened. One row per day, newest first.
-- Good: reports on most days. A quiet day is normal with few users.
-- If not: 3 or more empty days in a row means nobody opened the app, or the reports are broken. Open the app
--   on your iPhone, wait a few seconds, and run this again: today's count should go up by one.
-- Android sends none yet, people can turn reports off, and they're deleted after 90 days.
select d::date as day,
       case when count(r.id) > 0 then '✅ Arriving' else '· none' end as status,
       count(r.id) as reports,
       count(distinct r.model) as iphone_models,
       string_agg(distinct r.build, ', ') as app_builds,
       round(percentile_cont(0.5) within group (order by r.tti_ms)) as typical_open_ms
from generate_series(current_date - 29, current_date, interval '1 day') d
left join public.startup_reports r on r.day = d::date
group by d order by d desc;
