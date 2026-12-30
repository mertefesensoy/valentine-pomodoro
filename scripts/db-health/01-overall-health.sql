-- 01 · OVERALL HEALTH: start here.
-- Every row should say ✅. Anything that needs a look is sorted to the top, with the tab to open next.
with checks(n, area, question, ok, answer, open_next) as (
    select 1, 'Running', 'Has the database been up for a while?',
           pg_postmaster_start_time() < now() - interval '1 hour',
           'Up for ' || extract(day from now() - pg_postmaster_start_time()) || ' days', '02'
    union all
    select 2, 'Running', 'Is there room for more connections?',
           count(*) < 0.75 * current_setting('max_connections')::int,
           count(*) || ' of ' || current_setting('max_connections') || ' in use', '02'
    from pg_stat_activity
    union all
    select 3, 'Running', 'Is anything stuck?', count(*) = 0, count(*) || ' stuck', '02'
    from pg_stat_activity
    where backend_type = 'client backend' and pid <> pg_backend_pid()
      and (cardinality(pg_blocking_pids(pid)) > 0
           or (state <> 'idle' and now() - state_change > interval '5 minutes'))
    union all
    select 4, 'Running', 'Is it well below the Free plan''s 500 MB?',
           pg_database_size(current_database()) < 400 * 1024 * 1024::bigint,
           pg_size_pretty(pg_database_size(current_database())) || ' used', '12'
    union all
    select 5, 'Running', 'Did every scheduled job succeed this week?',
           count(*) filter (where status = 'failed') = 0 and max(start_time) > now() - interval '1 day',
           count(*) || ' runs, ' || count(*) filter (where status = 'failed') || ' failed', '11'
    from cron.job_run_details where start_time > now() - interval '7 days'
    union all
    select 6, 'App', 'Are phones still sending analytics?',
           coalesce(max(day) >= current_date - 3, false),
           coalesce('Last report ' || max(day), 'No reports at all'), '03'
    from public.startup_reports
    union all
    select 7, 'Security', 'Is row-level security on for every table?',
           count(*) filter (where not c.relrowsecurity) = 0,
           count(*) filter (where c.relrowsecurity) || ' of ' || count(*) || ' tables', '08'
    from pg_class c where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')
    union all
    select 8, 'Security', 'Are all tables closed to signed-out visitors?', count(*) = 0,
           count(*) || ' tables open to them', '08'
    from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm')
      and (has_any_column_privilege('anon', c.oid, 'select, insert, update') or has_table_privilege('anon', c.oid, 'delete, truncate'))
    union all
    select 9, 'Security', 'Can signed-in people change tables only through the app''s functions?', count(*) = 0,
           count(*) || ' tables they can write to directly', '08'
    from pg_class c
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm')
      and (has_any_column_privilege('authenticated', c.oid, 'insert, update') or has_table_privilege('authenticated', c.oid, 'delete, truncate'))
    union all
    select 10, 'Security', 'Can signed-out visitors call only the start-up report?', count(*) = 0,
           coalesce('Also: ' || string_agg(p.proname, ', '), 'Yes, only report_startup'), '09'
    from pg_proc p
    where p.pronamespace = 'public'::regnamespace and p.proname <> 'report_startup'
      and p.prorettype not in ('trigger'::regtype, 'event_trigger'::regtype)
      and has_function_privilege('anon', p.oid, 'execute')
    union all
    select 11, 'Data', 'Does every account have a profile, and every couple two people?', sum(bad) = 0,
           sum(bad) || ' problems', '14'
    from (select count(*) as bad from auth.users u where not exists (select 1 from public.profiles p where p.id = u.id)
          union all
          select count(*) from public.couples c
          where (select count(*) from public.couple_members m where m.couple_id = c.id) <> 2) x
)
select case when ok then '✅ Good' else '⚠️ Look' end as status, area, question, answer,
       case when ok then '' else 'Tab ' || open_next end as open_next
from checks order by ok, n;
