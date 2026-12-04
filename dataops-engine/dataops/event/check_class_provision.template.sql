--************************************************************************************************
--************************************************************************************************
--**** Script to check for unsuccessful deployment queries 
--************************************************************************************************
--************************************************************************************************
use role accountadmin;
create or replace warehouse edmgt_wh
  WITH WAREHOUSE_SIZE = 'XSMALL' 
       WAREHOUSE_TYPE = 'STANDARD' 
       AUTO_SUSPEND = 180 
       AUTO_RESUME = TRUE
       INITIALLY_SUSPENDED = TRUE 
       MIN_CLUSTER_COUNT = 1 
       MAX_CLUSTER_COUNT = 1 
       SCALING_POLICY = 'STANDARD';

use warehouse edmgt_wh;

--================================================================================================
--==  Task 1: Get Query History
--================================================================================================

select "QUERY_TAG", "EXECUTION_STATUS", "QUERY_TEXT", "ERROR_MESSAGE"
from table(snowflake.information_schema.QUERY_HISTORY_BY_USER(
  USER_NAME => 'SNOWACE',  RESULT_LIMIT => 1000
)) 
where "QUERY_TAG" IN ('EDU_DEPLOYMENT') 
AND "EXECUTION_STATUS" NOT IN ('SUCCESS','RUNNING')
;

--================================================================================================
--==  Task 2: Generate HASH_AGG signatures for deployed database objects
--================================================================================================

use admin_db.util;

-- sproc to audit available private exchange listings
create or replace procedure sp_get_available_listings_hash_agg(exchange_name varchar)
    returns table(account_locator varchar, audit_type varchar, listing_count number, hash_agg number)
    language sql
    execute as caller
as
$$
DECLARE
    res RESULTSET;
BEGIN
    let sql_text := 'show terse available listings in data exchange ' || exchange_name;
    execute immediate :sql_text;
    let qid := (select last_query_id());
    let account_locator := (select current_account());
    res := (
        select
            :account_locator as account_locator
             , 'AVAILABLE_LISTING' as audit_type
             , count(*) as listing_count
             , hash_agg("share_name", "type", "state", "metadata") as hash_agg
        from table(result_scan(:qid))
        group by 1,2
        order by 1,2
    );
    return table(res);
END
$$
;

-- sproc to audit available shares
create or replace procedure sp_get_share_hash_agg()
    returns table(account_locator varchar, audit_type varchar, share_type varchar, share_count number, hash_agg number)
    language sql
    execute as caller
as
$$
DECLARE
    res RESULTSET;
BEGIN
    let sql_text := 'show shares';
    execute immediate :sql_text;
    let qid := (select last_query_id());
    let account_locator := (select current_account());
    res := (
        select
            :account_locator as account_locator
             , 'SHARE' as audit_type
             , "kind" as share_type
             , count(*) as share_count
             , hash_agg("kind", "owner_account", "name", "database_name", "to", "owner", "comment", "secure_objects_only") as hash_agg
        from table(result_scan(:qid))
        group by 1,2,3
        order by 1,2,3
    );
    return table(res);
END
$$
;

/*
create or replace procedure sp_get_show_grants_on_object_hash_agg(object_type varchar, object_path varchar, alias varchar)
returns table(account_locator varchar, audit_type varchar, object_type varchar, alias varchar, granted_to varchar, grantee_name varchar, grant_count number, hash_agg number)
language sql
execute as caller
as
$$
DECLARE
    res RESULTSET;
BEGIN
    let sql_text := 'show grants on ' || object_type || ' ' || object_path;
    execute immediate :sql_text;
    let qid := (select last_query_id());
    let account_locator := (select current_account());
    res := (
        select
            :account_locator as account_locator
            , 'ROLE' as audit_type
            , "granted_on" as object_type
            , :alias as alias
            , "granted_to"
            , "grantee_name"
            , count(*) as grant_count
            , hash_agg("privilege", "granted_on", "granted_to", "grantee_name", "granted_by_role_type") as hash_agg
        from table(result_scan(:qid))
        group by 1,2,3,4,5,6
        order by 1,2,3,4,5,6
    );
    return table(res);
END
$$
;
*/

-- sproc to audit grants to custom roles
create or replace procedure sp_get_show_grants_to_role_hash_agg()
    returns table(account_locator varchar, audit_type varchar, role_name varchar, object_type varchar, privilege_list varchar, count number, hash_agg number)
    language python
    runtime_version = 3.12
    packages = ('snowflake-snowpark-python[pandas]==1.53')
    artifact_repository = snowflake.snowpark.pypi_shared_repository
    handler = 'generate_report'
    execute as caller
as
$$
import concurrent.futures
import time

import pandas as pd

def generate_report(session):
    report_df = get_all_show_grant_to_role_hash_agg(session)
    return session.create_dataframe(report_df.sort_values(by=["ACCOUNT_LOCATOR", "AUDIT_TYPE", "ROLE_NAME"]))

def get_account_locator(session):
    try:
        sql_text = "select current_account()"
        df = session.sql(sql_text).collect()
        return df[0][0]
    except Exception as e:
        raise Exception(e)

def get_show_grant_to_role_hash_agg(session, account_locator, role_name):
    try:
        # get the results of SHOW GRANTS TO ROLE for a specific role_name
        sql_text = f"show grants to role {role_name}"
        # execute async and track by query_id
        async_job = session.sql(sql_text).collect_nowait()
        qid = async_job.query_id
        while not async_job.is_done():
            time.sleep(5)
        if not async_job.is_failed():
            # filter the result set using RESULT_SCAN()
            sql_text = f"""
                select
                    '{account_locator}' as account_locator
                    , 'ROLE' as audit_type
                    , '{role_name}' as role_name
                    , "granted_on" as object_type
                    , trim(listagg(distinct "privilege", ', ') within group (order by "privilege")) as privilege_list
                    , count(*)
                    , hash_agg(
                        "privilege"
                        , "granted_on"
                        , iff("name" = '{account_locator}', 'SELF', "name")
                        , "granted_to"
                        , "grantee_name"
                    ) as hash_agg
                from table(result_scan('{qid}'))
                where true
                and "granted_on" not in (
                    'DIRECTORY_TABLE'
                    , 'EVENT_TABLE'
                    , 'RESOURCE_MONITOR'
                )
                group by 1,2,3,4
                order by 1,2,3,4
            """
            return session.sql(sql_text).to_pandas()
        else:
            raise Exception("async_job failed")
    except Exception as e:
        raise Exception(e)

def get_all_show_grant_to_role_hash_agg(session):
    try:
        # get the results of SNOW ROLES
        sql_text = "show roles"
        # execute async and track by query_id
        async_job = session.sql(sql_text).collect_nowait()
        qid = async_job.query_id
        while not async_job.is_done():
            time.sleep(5)
        if not async_job.is_failed():
            # filter the result set using RESULT_SCAN()
            sql_text = f"""
                select
                    "name"
                from table(result_scan('{qid}'))
                where true
                and (("name" ilike '%_ROLE') or ("name" ilike '%_RL')) -- filter custom role patterns used by ITL and PLAT
                and upper("name") not in (
                    'ALL_REGIONS_ROLE'
                    , 'EAST_ROLE'
                    , 'NORTH_ROLE'
                    , 'SOUTH_ROLE'
                    , 'WEST_ROLE'
                )
                order by 1
            """
            result_rows = session.sql(sql_text).collect()
            # get the account locator
            account_locator = get_account_locator(session)
            argument_tuples = [(session, account_locator, row[0]) for row in result_rows]
            report_df = None
            with concurrent.futures.ThreadPoolExecutor(max_workers=16) as executor:
                results = executor.map(get_show_grant_to_role_hash_agg, *zip(*argument_tuples))
                for result in results:
                    if report_df is not None and not report_df.empty:
                        report_df = pd.concat([report_df, result], ignore_index=True)
                    else:
                        report_df = result
                return report_df
        else:
            raise Exception(e)
    except Exception as e:
        raise Exception(e)
$$
;

-- sproc to audit resource monitors
create or replace procedure sp_get_show_resource_monitor_hash_agg()
    returns table(account_locator varchar, audit_type varchar, monitor_count number, hash_agg number)
    language sql
    execute as caller
as
$$
DECLARE
    res RESULTSET;
BEGIN
    let sql_text := 'show resource monitors';
    execute immediate :sql_text;
    let qid := (select last_query_id());
    let account_locator := (select current_account());
    res := (
        select
            :account_locator as account_locator
             , 'RESOURCE_MONITOR' as audit_type
             , count(*) as monitor_count
             , hash_agg(
                regexp_replace("name", '[_]*' || :account_locator || '[_]*', '', 1, 1, 'ie')
            , "credit_quota"
            , "level"
            , "frequency"
            , "notify_at"
            , "suspend_at"
            , "suspend_immediately_at"
            , "owner"
            , "notify_users"
               ) as hash_agg
        from table(result_scan(:qid))
        group by 1,2
        order by 1,2
    );
    return table(res);
END
$$
;

-- audit grants to custom role
call sp_get_show_grants_to_role_hash_agg();
-- audit resource monitors
call sp_get_show_resource_monitor_hash_agg();
-- audit shares
call sp_get_share_hash_agg();
-- audit private exchange listings
call admin_db.util.sp_get_available_listings_hash_agg('EDUCATION_SANDBOX');

--================================================================================================
--==  Task 9:  Cleanup
--================================================================================================
drop procedure admin_db.util.sp_get_available_listings_hash_agg(varchar);
drop procedure admin_db.util.sp_get_share_hash_agg();
--drop procedure admin_db.util.sp_get_show_grants_on_object_hash_agg(varchar, varchar, varchar);
drop procedure admin_db.util.sp_get_show_grants_to_role_hash_agg();
drop procedure admin_db.util.sp_get_show_resource_monitor_hash_agg();
drop warehouse edmgt_wh;
