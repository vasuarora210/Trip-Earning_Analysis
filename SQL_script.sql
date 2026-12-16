-- Milo Drive - Trip & Earnings Analysis (1-7 Aug 2024)
-- Views used by notebooks 2 and 3. Tables trips, payments, drivers are loaded in notebook 1.

-- One row per trip with all its payment rows added up.
-- A trip has 2 payment rows (trip order + fare adjustment), so payments are summed first,
-- otherwise joining straight to trips would double count.
drop view if exists trip_level;
create view trip_level as
with trip_pay as (
    select trip_uuid,
           count(*) as payment_rows,
           sum(your_earnings) as earnings,
           sum(paid_to_you) as payout,
           sum(cash_collected) as cash_collected,
           sum(toll) as toll,
           sum(tip) as tip,
           sum(tax_withheld) as tax_withheld,
           sum(max_fare_adj) as max_fare_adj
    from payments
    group by trip_uuid
)
select t.trip_uuid,
       t.driver_uuid,
       substr(t.driver_uuid, 1, 4) as driver,
       t.vehicle_uuid,
       t.number_plate,
       t.status,
       t.request_time,
       t.dropoff_time,
       date(t.request_time) as request_date,
       -- night shifts run past midnight, so a trip before 4am belongs to the previous day's shift
       date(t.request_time, '-4 hours') as shift_date,
       t.distance_km,
       -- cancelled trips with no payment earned nothing
       coalesce(p.payment_rows, 0) as payment_rows,
       coalesce(p.earnings, 0) as earnings,
       coalesce(p.payout, 0) as payout,
       coalesce(p.cash_collected, 0) as cash_collected,
       coalesce(p.toll, 0) as toll,
       coalesce(p.tip, 0) as tip,
       coalesce(p.tax_withheld, 0) as tax_withheld,
       coalesce(p.max_fare_adj, 0) as max_fare_adj
from trips t
left join trip_pay p on p.trip_uuid = t.trip_uuid;


-- Weekly summary, one row per driver.
-- avg trip value and earnings per km use completed trips only (a cancellation fee is not a trip).
drop view if exists driver_summary;
create view driver_summary as
select driver,
       driver_uuid,
       count(*) as trips_requested,
       sum(status = 'completed') as trips_completed,
       sum(status = 'rider_cancelled') as rider_cancelled,
       sum(status = 'driver_cancelled') as driver_cancelled,
       -- 1.0 * because sqlite divides integers as integers
       round(1.0 * sum(status = 'completed') / count(*), 3) as completion_rate,
       -- rider cancellations are not the driver's fault, so this one leaves them out
       round(1.0 * sum(status = 'completed') / sum(status in ('completed', 'driver_cancelled')), 3) as driver_completion_rate,
       round(sum(earnings), 2) as gross_earnings,
       round(sum(payout), 2) as net_payout,
       round(-sum(cash_collected), 2) as cash_collected,
       round(1.0 * sum(status = 'completed' and cash_collected < 0) / sum(status = 'completed'), 3) as cash_trip_share,
       round(sum(case when status = 'completed' then earnings end) / sum(status = 'completed'), 2) as avg_trip_value,
       round(sum(case when status = 'completed' then distance_km end), 1) as completed_km,
       round(avg(case when status = 'completed' then distance_km end), 2) as avg_km_per_trip,
       round(sum(case when status = 'completed' then earnings end)
             / sum(case when status = 'completed' then distance_km end), 2) as earnings_per_km,
       round(sum(max_fare_adj), 2) as max_fare_adj,
       count(distinct request_date) as active_days,
       count(distinct shift_date) as active_shift_days
from trip_level
group by driver, driver_uuid;


-- Per driver per calendar day. Days where payout goes below zero are flagged, not removed.
drop view if exists daily_driver;
create view daily_driver as
select driver,
       request_date,
       count(*) as trips_requested,
       sum(status = 'completed') as trips_completed,
       round(sum(earnings), 2) as gross_earnings,
       round(sum(payout), 2) as net_payout,
       round(-sum(cash_collected), 2) as cash_collected,
       round(sum(toll), 2) as toll,
       sum(status = 'completed' and cash_collected < 0) as cash_trips,
       round(sum(case when status = 'completed' then distance_km end), 1) as completed_km,
       sum(payout) < 0 as negative_payout
from trip_level
group by driver, request_date;


-- Same as daily_driver but by shift day (4am to 4am), so a night shift is not cut in two at midnight.
drop view if exists daily_driver_shift;
create view daily_driver_shift as
select driver,
       shift_date,
       count(*) as trips_requested,
       sum(status = 'completed') as trips_completed,
       round(sum(earnings), 2) as gross_earnings,
       round(sum(payout), 2) as net_payout,
       round(-sum(cash_collected), 2) as cash_collected,
       round(sum(toll), 2) as toll,
       sum(status = 'completed' and cash_collected < 0) as cash_trips,
       round(sum(case when status = 'completed' then distance_km end), 1) as completed_km,
       sum(payout) < 0 as negative_payout
from trip_level
group by driver, shift_date;
