-- 12 · HOW BIG IS IT?
-- The Free plan allows 500 MB for the whole database. Over that, it turns read-only and the app can't save.
-- "leftover_rows" are deleted or old versions of rows. Postgres clears them by itself once there are enough.
-- Good: the top row far below 500 MB. Small tables with some leftovers are normal.
select * from (
    select 0 as "#", 'WHOLE DATABASE' as table_name, pg_size_pretty(pg_database_size(current_database())) as size,
           round(100.0 * pg_database_size(current_database()) / (500 * 1024 * 1024::bigint), 1) as percent_of_free_plan,
           null::bigint as rows, null::bigint as leftover_rows, null::timestamptz as last_cleanup
    union all
    select row_number() over (order by pg_total_relation_size(relid) desc), schemaname || '.' || relname,
           pg_size_pretty(pg_total_relation_size(relid)),
           round(100.0 * pg_total_relation_size(relid) / (500 * 1024 * 1024::bigint), 2),
           n_live_tup, n_dead_tup, date_trunc('second', greatest(last_vacuum, last_autovacuum))
    from pg_stat_user_tables where schemaname in ('public', 'auth', 'cron')
) x where "#" <= 15 order by "#";
