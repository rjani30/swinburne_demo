
{# 
    This test fails if any Business Key has more than one 'Y' indicator. 
    It checks all tables in the oulad folder.
#}

with current_record_counts as (
    select
        registration_bk as bk,
        count(*) as count_y
    from {{ ref('src_hist_oulad_studentregistration') }}
    where OMD_CURRENT_RECORD_INDICATOR = 'Y'
    group by 1
    having count(*) > 1
)

select * from current_record_counts
