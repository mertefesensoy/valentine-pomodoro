-- 02 · WHAT IS RUNNING RIGHT NOW
-- Who is connected, and whether anything is stuck. The limit is 60 connections.
-- Good: every row ✅. "Idle" is normal: Supabase's own services keep connections open, waiting.
-- If not: a query active for over 5 minutes, or a "waiting on another query" row, is slowing the app down.
select * from (
select case when bool_or(cardinality(pg_blocking_pids(pid)) > 0) then '⚠️ Waiting on another query'
            when state <> 'idle' and max(now() - state_change) > interval '5 minutes' then '⚠️ Running too long'
            else '✅ Good' end as status,
       usename as connected_as,
       coalesce(nullif(application_name, ''), '(no name)') as program,
       state,
       count(*) as connections,
       date_trunc('second', max(now() - state_change)) as longest_in_this_state
from pg_stat_activity
where backend_type = 'client backend' and pid <> pg_backend_pid()
group by usename, application_name, state
) x order by status like '✅%', connections desc;
