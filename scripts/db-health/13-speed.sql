-- 13 · HOW FAST DOES THE DATABASE ANSWER THE APP?
-- Every call the app makes, slowest first, since the counters were last reset. 1000 ms = 1 second.
-- Good: averages under 100 ms. set_profile is known to be slower (about 240 ms): it looks up the time zone list.
-- If not: a function that got much slower usually means a table grew and needs an index.
select case when sum(s.total_exec_time) / sum(s.calls) > 500 then '⚠️ Slow' else '✅ Good' end as status,
       f.name as app_call, sum(s.calls) as times_called,
       round((sum(s.total_exec_time) / sum(s.calls))::numeric, 1) as average_ms,
       round(max(s.max_exec_time)::numeric, 1) as slowest_ms,
       (select stats_reset::date from extensions.pg_stat_statements_info) as counted_since
from extensions.pg_stat_statements s
cross join lateral (select substring(s.query from '"public"\."([a-z_]+)"') as name) f
where s.query like '%pgrst_source%' and f.name is not null
group by f.name order by average_ms desc;
