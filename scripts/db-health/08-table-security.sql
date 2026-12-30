-- 08 · WHO CAN TOUCH EACH TABLE?
-- Row-level security (RLS) means the database itself checks every row a person asks for.
-- Good: every row ✅. RLS on, nothing for signed-out visitors, and signed-in people can read at most.
--   Writing goes through the app's functions (tab 09). "No rules" with no access means fully closed: only functions reach it.
-- If not: treat it as urgent, since the app's key is public and anyone can try it.
select * from (
select case when not c.relrowsecurity then '❌ RLS is off'
            when a.visitors <> '' then '❌ Open to signed-out visitors'
            when a.members like '%write%' then '⚠️ People can write directly'
            when exists (select 1 from pg_policies p where p.schemaname = 'public' and p.tablename = c.relname and p.qual = 'true')
                then '⚠️ A rule lets everyone in'
            else '✅ Good' end as status,
       c.relname as table_name,
       c.relrowsecurity as rls_on,
       coalesce(nullif(a.visitors, ''), 'nothing') as signed_out_visitors_can,
       coalesce(nullif(a.members, ''), 'nothing') as signed_in_people_can,
       coalesce((select string_agg(p.policyname, '; ') from pg_policies p
                 where p.schemaname = 'public' and p.tablename = c.relname), 'No rules') as rules
from pg_class c
cross join lateral (select
    concat_ws(' + ', case when has_any_column_privilege('anon', c.oid, 'select') then 'read' end,
        case when has_any_column_privilege('anon', c.oid, 'insert, update') or has_table_privilege('anon', c.oid, 'delete, truncate') then 'write' end) as visitors,
    concat_ws(' + ', case when has_any_column_privilege('authenticated', c.oid, 'select') then 'read' end,
        case when has_any_column_privilege('authenticated', c.oid, 'insert, update') or has_table_privilege('authenticated', c.oid, 'delete, truncate') then 'write' end) as members
) a
where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm')
) x order by status like '✅%', table_name;
