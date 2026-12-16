-- Read-only checks; safe to run on the Supabase project.
begin read only;
select pg_database_size(current_database()) as bytes,
       pg_database_size(current_database()) < 350000000 as below_warning;
select jobname,schedule,active from cron.job
where jobname in ('ev-backup-retention','nap-availability-every-15-minutes');
select l.metadata->>'batch_id' as batch_id, count(distinct l.station_id) as linked_stations,
       count(distinct sc.external_id) as mapped_connectors
from public.station_source_links l
left join public.nap_staging_connectors sc
  on sc.batch_id::text=l.metadata->>'batch_id' and sc.station_external_id=l.external_id
where l.source='nap' group by 1;
select count(*) as connectors,max(availability_updated_at) as latest_availability,
       count(*) filter (where availability_updated_at > now()-interval '5 minutes') as fresh_connectors
from public.connectors;
select count(*) as prices,max(observed_at) as latest_price from public.station_ad_hoc_price_components;
select count(*) as snapshots,min(observed_at) as oldest_snapshot from public.availability_snapshots;
rollback;
