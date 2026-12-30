-- 14 · IS THE DATA CONSISTENT?
-- Looks for rows that shouldn't exist. Good: every row ✅ with 0 found.
-- If not: don't delete anything yet. There are no backups, so a deleted row can't be brought back. Find out why first.
select case when found = 0 then '✅ Good' else '⚠️ Look' end as status, problem, found from (
    select 'Accounts without a profile' as problem, count(*) as found
        from auth.users u where not exists (select 1 from public.profiles p where p.id = u.id)
    union all select 'Couples that don''t have exactly two people', count(*)
        from public.couples c where (select count(*) from public.couple_members m where m.couple_id = c.id) <> 2
    union all select 'Notes to or from someone outside the couple', count(*)
        from public.love_notes n where not exists (select 1 from public.couple_members m where m.couple_id = n.couple_id and m.user_id = n.author_id)
                                    or not exists (select 1 from public.couple_members m where m.couple_id = n.couple_id and m.user_id = n.recipient_id)
    union all select 'Days that belong to a deleted account', count(*)
        from public.daily_stats d where d.owner_kind = 'user' and not exists (select 1 from public.profiles p where p.id = d.owner_id)
    union all select 'Days with over 24 hours of focus, or in the future', count(*)
        from public.daily_stats where focus_ms > 86400000 or day_key > current_date + 1
    union all select 'Expired codes that should have been deleted', count(*)
        from public.invites where used_at is null and expires_at < now() - interval '2 days'
    union all select 'Start-up reports older than the 90 days promised', count(*)
        from public.startup_reports where day < current_date - 91
    union all select 'Broken indexes', count(*) from pg_index where not indisvalid
) x order by found desc, problem;
