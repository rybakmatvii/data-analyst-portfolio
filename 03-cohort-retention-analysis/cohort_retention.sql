--підсумковий проєкт--
with 
cleaned_users as (
    select 
        user_id,
        promo_signup_flag,
        trim(signup_datetime) as clean_signup_str,
        split_part(trim(signup_datetime), ' ', 1) as raw_date_str
    from project.cohort_users_raw
    where signup_datetime is not null
),
formatted_users as (
    select 
        user_id,
        promo_signup_flag,
        regexp_replace(raw_date_str, '[./]', '-', 'g') as normalized_date_str
    from cleaned_users
),
parsed_users as (
    select 
        user_id,
        promo_signup_flag,
        case 
            when normalized_date_str ~ '^\d{1,2}-\d{1,2}-\d{4}$' then to_timestamp(normalized_date_str, 'dd-mm-yyyy')
            when normalized_date_str ~ '^\d{1,2}-\d{1,2}-\d{2}$' then to_timestamp(normalized_date_str, 'dd-mm-yy')
            else null
        end as signup_timestamp
    from formatted_users
),
cleaned_events as (
    select 
        user_id,
        event_type,
        trim(event_datetime) as clean_event_str,
        split_part(trim(event_datetime), ' ', 1) as raw_event_date_str
    from project.cohort_events_raw
    where event_datetime is not null 
      and event_type is not null 
      and event_type != 'test_event'
),
formatted_events as (
    select 
        user_id,
        event_type,
        regexp_replace(raw_event_date_str, '[./]', '-', 'g') as normalized_event_date_str
    from cleaned_events
),
parsed_events as (
    select 
        user_id,
        event_type,
        case 
            when normalized_event_date_str ~ '^\d{1,2}-\d{1,2}-\d{4}$' then to_timestamp(normalized_event_date_str, 'dd-mm-yyyy')
            when normalized_event_date_str ~ '^\d{1,2}-\d{1,2}-\d{2}$' then to_timestamp(normalized_event_date_str, 'dd-mm-yy')
            else null
        end as event_timestamp
    from formatted_events
),
joined_data as (
    select 
        u.promo_signup_flag,
        date_trunc('month', u.signup_timestamp)::date as cohort_month,
        date_trunc('month', e.event_timestamp)::date as activity_month,
        (extract(year from e.event_timestamp) - extract(year from u.signup_timestamp)) * 12 
        + (extract(month from e.event_timestamp) - extract(month from u.signup_timestamp)) as month_offset,
        u.user_id
    from parsed_users u
    join parsed_events e on u.user_id = e.user_id
    where u.signup_timestamp is not null 
      and e.event_timestamp is not null
      and e.event_timestamp >= u.signup_timestamp
)
select 
    promo_signup_flag,
    cohort_month,
    month_offset,
    count(distinct user_id) as users_total
from joined_data
where activity_month >= '2025-01-01' 
  and activity_month <= '2025-06-30'
group by promo_signup_flag, cohort_month, month_offset
order by promo_signup_flag, cohort_month, month_offset;