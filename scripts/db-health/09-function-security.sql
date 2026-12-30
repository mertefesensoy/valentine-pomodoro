-- 09 · WHO CAN CALL EACH FUNCTION?
-- Functions are the app's only way to write. Most run with full rights, so who may call them matters.
-- Good: every row ✅. Signed-out visitors reach only report_startup, and every full-rights function has a fixed search path
--   (which stops someone swapping in a fake table).
-- If not: "New" means a function the app didn't have on 2026-12-30. Check that you meant to open it, then add it to the list below.
with expected(name) as (values ('create_invite'), ('export_my_data'), ('home_snapshot'), ('is_couple_member'), ('is_partner_of'),
    ('mark_note_shown'), ('preview_invite'), ('redeem_invite'), ('report_day'), ('report_startup'), ('send_note'), ('set_profile'), ('unpair')),
f as (
    select p.proname as name, p.prosecdef as full_rights,
           coalesce(array_to_string(p.proconfig, ',') like '%search_path=%', false) as fixed_path,
           has_function_privilege('anon', p.oid, 'execute') and not t.internal as visitors,
           has_function_privilege('authenticated', p.oid, 'execute') and not t.internal as members,
           t.internal
    from pg_proc p
    cross join lateral (select p.prorettype in ('trigger'::regtype, 'event_trigger'::regtype) as internal) t
    where p.pronamespace = 'public'::regnamespace and p.prokind = 'f'
)
select * from (
select case when visitors and name <> 'report_startup' then '❌ Open to signed-out visitors'
            when members and name not in (select e.name from expected e) then '⚠️ New: did you mean to open it?'
            when full_rights and not fixed_path then '⚠️ No fixed search path'
            else '✅ Good' end as status,
       name as function_name,
       case when internal then 'Nobody: the database runs it' when visitors then 'Anyone, signed in or not'
            when members then 'Signed-in people' else 'Only you' end as who_can_call_it,
       full_rights as runs_with_full_rights, fixed_path as fixed_search_path
from f
) x order by status like '✅%', who_can_call_it = 'Only you', who_can_call_it, function_name;
