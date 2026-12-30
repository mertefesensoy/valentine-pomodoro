-- 04 · HOW FAST DOES THE APP OPEN, BY VERSION?
-- typical_ms: half of launches are faster. slow_ms: 9 in 10 are faster. Lower is better.
-- "eager" and "deferred" are the two start-up orders each phone is given at random, to see which is faster.
-- Good: a new build is about as fast as the one before it.
-- Careful: under about 30 reports, the numbers jump around, so don't read much into them.
select build, arm as startup_order, count(*) as reports,
       case when count(*) < 30 then 'too few to judge' else 'enough' end as sample,
       round(percentile_cont(0.5) within group (order by tti_ms)) as typical_ms,
       round(percentile_cont(0.9) within group (order by tti_ms)) as slow_ms,
       max(tti_ms) as slowest_ms,
       min(day) as first_day, max(day) as last_day
from public.startup_reports
group by build, arm order by build::int desc, arm;
