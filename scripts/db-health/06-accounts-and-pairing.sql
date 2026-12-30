-- 06 · HOW MANY PEOPLE, AND HOW MANY COUPLES?
-- App Review's three made-up partners are left out. No names or ids are shown.
with people as (select id, created_at from auth.users where id <> all (public.review_partner_ids()))
select * from (
    select 1 as "#", 'Accounts' as what, count(*) as how_many, 'People who signed in with Apple' as meaning from people
    union all select 2, 'New in the last 7 days', count(*), 'Accounts made this week' from people where created_at > now() - interval '7 days'
    union all select 3, 'New in the last 30 days', count(*), 'Accounts made this month' from people where created_at > now() - interval '30 days'
    union all select 4, 'Couples', count(*), 'Pairs right now' from public.couples
    union all select 5, 'Accounts without a partner', count(*), 'Signed in, but never paired, or unpaired since'
        from people p where not exists (select 1 from public.couple_members m where m.user_id = p.id)
    union all select 6, 'Seen in the last 7 days', count(distinct s.user_id), 'Their app renewed its sign-in this week'
        from auth.sessions s join people p on p.id = s.user_id where s.updated_at > now() - interval '7 days'
    union all select 7, 'Codes waiting to be used', count(*), 'Pairing codes that still work'
        from public.invites where used_at is null and expires_at > now() and created_by <> all (public.review_partner_ids())
) x order by "#";
