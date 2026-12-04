use role securityadmin;
alter session set query_tag = 'EDU_DEPLOYMENT';

create role IF NOT EXISTS {{ env.EVENT_USER_NAME }}_learner_rl;

create user IF NOT EXISTS {{ env.EVENT_USER_NAME }}
display_name='{{ env.EVENT_USER_NAME }} login'
login_name={{ env.EVENT_USER_NAME }}
password='{{ env.EVENT_USER_PASSWORD }}'
must_change_password=true
TYPE = PERSON
default_warehouse = {{ env.EVENT_USER_NAME }}_wh
default_role={{ env.EVENT_USER_NAME }}_learner_rl
default_secondary_roles=();

grant role {{ env.EVENT_USER_NAME }}_learner_rl to user {{ env.EVENT_USER_NAME }};
grant ownership on user {{ env.EVENT_USER_NAME }} to role {{ env.EVENT_USER_NAME }}_learner_rl;
grant role {{ env.EVENT_USER_NAME }}_learner_rl to role SYSADMIN;


use role accountadmin;
use schema snowflake.account_usage;
grant database role USAGE_VIEWER to role {{ env.EVENT_USER_NAME }}_learner_rl;

USE ROLE SECURITYADMIN;

-- we also need a second role for each user (used in exercise 1)
create role IF NOT EXISTS {{ env.EVENT_USER_NAME }}_create_db_rl;

-- assign this second role to the user 
grant role {{ env.EVENT_USER_NAME }}_create_db_rl to user {{ env.EVENT_USER_NAME }};

-- I don't think they need ownership of this role - fine to stay with SECURITYADMIN

-- also grant this role to SYSADMIN for oversight
grant role {{ env.EVENT_USER_NAME }}_create_db_rl to role SYSADMIN;

-- switch to sysadmin to create new objects
USE ROLE SYSADMIN;

-- NEED TO GRANT THIS TO BOTH ROLES
grant create database on account to role {{ env.EVENT_USER_NAME }}_create_db_rl;
grant create database on account to role {{ env.EVENT_USER_NAME }}_learner_rl;

-- create a notebooks database - the new role should own it
create database if not exists {{ env.EVENT_USER_NAME }}_resources_db;

-- create a new schema under this db
create schema if not exists {{ env.EVENT_USER_NAME }}_resources_db.notebooks;

-- the new role should own the new database and schema
GRANT OWNERSHIP ON DATABASE {{ env.EVENT_USER_NAME }}_resources_db TO ROLE {{ env.EVENT_USER_NAME }}_learner_rl;
GRANT OWNERSHIP ON SCHEMA {{ env.EVENT_USER_NAME }}_resources_db.notebooks TO ROLE {{ env.EVENT_USER_NAME }}_learner_rl;

-- create a stage
CREATE STAGE IF NOT EXISTS {{ env.EVENT_USER_NAME }}_resources_db.notebooks.notebook_files DIRECTORY = (ENABLE = TRUE);

-- grant ownership to the new role
GRANT OWNERSHIP ON STAGE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.notebook_files TO ROLE {{ env.EVENT_USER_NAME }}_learner_rl;

-- copy notebook starter file from the common_db location
-- ECI-11464 - SPT - reduce account provisioning time for the Platform Training class
-- copy files into @{{ env.EVENT_USER_NAME }}_resources_db.notebooks.notebook_files/ from @COMMON_DB.RESOURCES.NOTEBOOK_FILES/;

-- create a WH for the new user
create warehouse if not exists {{ env.EVENT_USER_NAME }}_wh WAREHOUSE_SIZE = XSMALL;

grant ALL PRIVILEGES on warehouse {{ env.EVENT_USER_NAME }}_wh to role {{ env.EVENT_USER_NAME }}_learner_rl;
grant ALL PRIVILEGES on warehouse {{ env.EVENT_USER_NAME }}_wh to role {{ env.EVENT_USER_NAME }}_create_db_rl;

-- create an SP to build all user notebooks 1-9
CREATE or replace PROCEDURE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.create_notebook_ln(language STRING DEFAULT '/en/')
    RETURNS string
    LANGUAGE SQL
    EXECUTE AS OWNER
    AS
    $$
    DECLARE
copy_files_cmd STRING;
BEGIN

        -- language options:
        -- the path to a specific set of language notebooks is set by the parameter passed into this SP
        -- english is '/en/'
        -- other languages are '/locales/shortcode/'
            -- for example: ja is '/locales/ja/'
            --              ko is '/locales/ko/'

        -- Create Shared Workspace for Lab Notebook Files. Source files are in @training_db.spcs.labs/notebookfiles
        CREATE OR REPLACE WORKSPACE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.{{ env.EVENT_USER_NAME }}_LABS;
        GRANT OWNERSHIP ON WORKSPACE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.{{ env.EVENT_USER_NAME }}_LABS TO ROLE {{ env.EVENT_USER_NAME }}_LEARNER_RL;
        ALTER WORKSPACE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.{{ env.EVENT_USER_NAME }}_LABS ADD LIVE VERSION FROM LAST;

        copy_files_cmd := 'COPY FILES INTO snow://workspace/{{ env.EVENT_USER_NAME }}_resources_db.notebooks.{{ env.EVENT_USER_NAME }}_LABS/versions/live/ from @COMMON_DB.RESOURCES.NOTEBOOK_FILES' || language || ';';
EXECUTE IMMEDIATE copy_files_cmd;

RETURN 'success';
END;
    $$;

GRANT OWNERSHIP ON PROCEDURE {{ env.EVENT_USER_NAME }}_resources_db.notebooks.create_notebook_ln(STRING) TO ROLE {{ env.EVENT_USER_NAME }}_learner_rl;
-- need to grant each user the privileges to see the ADMIN cost management pages in Snowsight
use role accountadmin;
use schema snowflake.account_usage;
grant database role USAGE_VIEWER to role {{ env.EVENT_USER_NAME }}_learner_rl;
GRANT DATABASE ROLE GOVERNANCE_VIEWER TO ROLE {{ env.EVENT_USER_NAME }}_learner_rl;

-- MFA BYPASS
USE ROLE ACCOUNTADMIN;
EXECUTE TASK ADMIN_DB.UTIL.MFA_USERS_BYPASS;

-- Wait for the serverless task to finish before checking results.
SELECT SYSTEM$WAIT(10);

-- Verify the task run succeeded and how many users were processed.
SELECT
    name,
    state,
    completed_time,
    return_value,
    error_code,
    error_message
FROM TABLE(ADMIN_DB.INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'MFA_USERS_BYPASS',
    SCHEDULED_TIME_RANGE_START => DATEADD('minute', -5, CURRENT_TIMESTAMP())
))
ORDER BY completed_time DESC
LIMIT 5;

-- Confirm MINS_TO_BYPASS_MFA is set on every PERSON user.
-- Rows where mins_to_bypass_mfa is NULL or 0 will still prompt for MFA.
SHOW USERS;
SELECT
    "name"               AS user_name,
    "type"               AS user_type,
    "mins_to_bypass_mfa" AS mins_to_bypass_mfa
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
WHERE "type" = 'PERSON'
ORDER BY "name";