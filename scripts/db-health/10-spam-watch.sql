-- 10 · IS ANYONE ABUSING IT?
-- New accounts, notes and start-up reports per day. Anyone can send start-up reports without signing in,
-- so a flood would show here first.
-- Good: every row ✅, with small, steady numbers.
-- If not: "Unusual" means over 5 times the usual daily number (and at least 50). A new release or an App Store feature
--   can do that too, so check tab 03 for real app builds before worrying.
with days as (select d::date as day from generate_series(current_date - 29, current_date, interval '1 day') d),
counts as (
    select day,
           (select count(*) from auth.users u where u.created_at::date = day) as new_accounts,
           (select count(*) from public.love_notes n where n.created_at::date = day) as notes_sent,
           (select count(*) from public.startup_reports r where r.day = days.day) as startup_reports
    from days
)
select case when new_accounts >= greatest(50, 5 * avg(new_accounts) over ())
              or notes_sent >= greatest(50, 5 * avg(notes_sent) over ())
              or startup_reports >= greatest(50, 5 * avg(startup_reports) over ()) then '⚠️ Unusual' else '✅ Normal' end as status,
       day, new_accounts, notes_sent, startup_reports,
       case when day = current_date then (select count(*) from public.profiles
            where failed_redeems >= 5 and failed_redeems_at > now() - interval '1 hour') end as locked_out_for_guessing_codes
from counts order by day desc;
