-- 11 · ARE THE SCHEDULED JOBS RUNNING?
-- Small clean-up jobs the database runs by itself. Times are UTC, so add 3 hours for Istanbul.
-- Good: every row ✅, with no failures.
-- If not: a failed "delete" job means data is being kept longer than the privacy policy promises.
select * from (
select case when not j.active then '⚠️ Switched off'
            when max(r.start_time) is null or max(r.start_time) < now() - interval '25 hours' then '⚠️ Not running'
            when count(*) filter (where r.status = 'failed') > 0 then '⚠️ Has failed this week'
            else '✅ Good' end as status,
       j.jobname as job,
       case j.jobname when 'delete-old-startup-reports' then 'Deletes start-up reports after 90 days'
                      when 'delete-expired-invites' then 'Deletes unused pairing codes a day after they expire'
                      when 'review-partner-days' then 'Keeps App Review''s made-up partners looking active'
                      else 'New: not described here yet' end as what_it_does,
       j.schedule, count(r.runid) as runs_this_week,
       count(*) filter (where r.status = 'failed') as failures,
       date_trunc('second', max(r.start_time)) as last_run
from cron.job j
left join cron.job_run_details r on r.jobid = j.jobid and r.start_time > now() - interval '7 days'
group by j.jobid, j.jobname, j.schedule, j.active
) x order by status like '✅%', job;
