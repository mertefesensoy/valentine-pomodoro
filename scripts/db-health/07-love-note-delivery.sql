-- 07 · ARE LOVE NOTES GETTING THROUGH?
-- One row per person who has been sent notes. This never shows what a note says, or who anyone is.
-- The app shows ONE waiting note each time its reader finishes a focus session with the app open, oldest first.
-- So waiting notes are normal, and someone who gets many notes but rarely focuses builds up a queue.
-- Good: ✅ or ⏳. If not: ⚠️ means the reader finished 5 or more sessions on later days, and none showed a note.
--   They may have "Show love notes" off (then notes wait on their partner's card), or it's a bug.
with readers as (
    select n.couple_id, n.recipient_id, count(*) as received, count(n.shown_at) as shown,
           count(*) filter (where n.shown_at is null) as waiting,
           min(n.created_at) filter (where n.shown_at is null) as oldest_waiting,
           max(n.shown_at) as last_shown
    from public.love_notes n group by n.couple_id, n.recipient_id
),
focus as (
    select r.*, (select coalesce(sum(d.sessions), 0) from public.daily_stats d
                 where d.owner_kind = 'user' and d.owner_id = r.recipient_id
                   and d.day_key > greatest(r.oldest_waiting, r.last_shown)::date) as sessions_without_a_note
    from readers r
)
select case when waiting = 0 then '✅ All shown'
            when sessions_without_a_note >= 5 then '⚠️ Not getting through'
            else '⏳ Waiting for a focus session' end as status,
       'Couple ' || dense_rank() over (order by couple_id) as couple,
       'Reader ' || row_number() over (partition by couple_id order by recipient_id) as reader,
       received, shown, waiting, oldest_waiting::date, last_shown::date,
       case when waiting > 0 then sessions_without_a_note end as sessions_without_a_note
from focus order by (waiting > 0 and sessions_without_a_note >= 5) desc, waiting desc;
