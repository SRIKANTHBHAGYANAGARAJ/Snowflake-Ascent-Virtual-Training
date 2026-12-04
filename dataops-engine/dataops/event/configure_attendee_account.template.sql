-- ====================================================================================================================
-- Common setup for all EDU course lab account deployments
-- ====================================================================================================================
use role sysadmin;

alter session set query_tag = 'EDU_DEPLOYMENT';

use role useradmin;
create user if not exists SNOWACE
    rsa_public_key = '{{ env.EDU_PUB_KEY }}'
    email = 'edu-account-ops-dl@snowflake.com'
    type = SERVICE
    default_role = 'ACCOUNTADMIN'
;
use role securityadmin;
grant role accountadmin to user SNOWACE;

-- Enable cross-region inference for Cortex AI products
use role accountadmin;
alter account set CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';
grant database role SNOWFLAKE.CORTEX_USER to role public;

-- === Course SQL (DCM managed) ===
--************************************************************************************************
--************************************************************************************************
--**** Script to provision a new account
--**** Last updated 11/01/2019   V1.9.5
--**** 
--**** New Fixes This Version
--**** 1. Correct spelling on traininglab.  In once case the schema is spelled training_lab
--****    when using snowsql, use -D account=[account name] on the snowsql commandline
--**** 2. Drops the edmgt_wh warehouse at the end of the script
--**** 3. cloned store_sales table into training_db.traininglab
--**** 4. Add LINEITEM_CLSTR to trainin_db.traininglab
--**** 5. Added scripts to create student logins
--************************************************************************************************
--************************************************************************************************
use role sysadmin;

alter session set query_tag = 'EDU_DEPLOYMENT'; 

create or replace warehouse edmgt_wh
  WITH WAREHOUSE_SIZE = 'X-LARGE' 
       WAREHOUSE_TYPE = 'STANDARD' 
       AUTO_SUSPEND = 180 
       AUTO_RESUME = TRUE
       INITIALLY_SUSPENDED = TRUE 
       MIN_CLUSTER_COUNT = 1 
       MAX_CLUSTER_COUNT = 1 
       SCALING_POLICY = 'STANDARD';

-- patch for BCR-2378
CALL SNOWFLAKE.LOCAL.GRANT_TO_PUBLIC_APPLICATION_ROLE(
  'APP_ROLE',
  'CORTEX-MODEL-ROLE-ALL'
);
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-ALL" TO ROLE PUBLIC;

--================================================================================================
--==  Task:  Set Account Grants
--================================================================================================
use role accountadmin;

-- Streamlit requires GRANT READ SESSION ON ACCOUNT to owner role to use current_role()
GRANT READ SESSION ON ACCOUNT TO ROLE sysadmin;

--================================================================================================
--==  Task:  create a COMMON_WH
--================================================================================================

-- create a COMMON_WH that students can use until they have their own one created in lab 1 
use role sysadmin;
USE WAREHOUSE common_wh;

--================================================================================================
--==  Task:  Add COMMON_DB 
--================================================================================================

use role sysadmin;

-- compute pools
use role accountadmin;
alter compute pool SYSTEM_COMPUTE_POOL_CPU set MAX_NODES = 500;

-- NOTEBOOK FILES -COPY FROM EXTERNAL TO INTERNAL STAGE
use role sysadmin;

-- Files uploaded from repo (replaces S3 sync)
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/es-mx/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/locales/es-mx/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/fr/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_1_interacting_with_snowflake.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_2_identity_and_access.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_3_database_object_hierarchy.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_5_warehouses_and_context.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_6_load_wizard_marketplace.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_7_check_your_code.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @common_db.resources.notebook_files/locales/zh-cn/ auto_compress=false overwrite=true;
alter stage common_db.resources.notebook_files refresh;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_account_overview_ui_small_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_account_overview_ui_small_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_account_overview_ui_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_account_overview_ui_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_admin_menu_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_artichokes_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_classify_text_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_classify_text_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_code_block_header.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_copy_clipboard.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_copy_code.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_copy_code2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_create_ff.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_create_stage.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_expand_sql.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_expand_sql2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_explore_streamlit_app.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_get_started.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_iterative_process.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_proceed_confirm.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_run_streamlit_app.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_sis_menu_option.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_streamlit_create_code.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_coco_upload_streamlit.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_complete_query_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_complete_query_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_complete_query_3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_complete_query_3_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_connect_notebook.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_connect_notebook_dialog.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_connect_notebook_dialog_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_consumption_ui_small_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_consumption_ui_small_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_consumption_ui_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_consumption_ui_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_cost_management_link_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_cost_management_link_1_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_create_database_dialog_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_create_stage_dialog_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_create_stage_new_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_databases_listing_page_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_databases_listing_page_2_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_databases_listing_page_3_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_gen_ai_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_gen_ai_1_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_gen_ai_1_v4.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_grant_privileges_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_json_data_extract.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_kb_table_query_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_list_command_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_load_data_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_load_data_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_load_data_3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_load_data_success_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_locate_root_depth_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_marketplace_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_marketplace_v3.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_new_features_small.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_new_stage_files.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_notebook_nav_4_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_notebook_run_options_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_object_browser_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_object_browser_2_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_object_browser_3_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_open_coco_panel.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_open_databases_page_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_open_table_details_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_parse_document_1 (1).png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_parse_document_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_pde_alpine_peaks_listing_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_query_details_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_query_history_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_root_depth_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_root_depth_add_rows_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_root_depth_zero_rows_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_root_depth_zero_rows_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_select_claude_opus_4.7.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_shutdown_and_close_lab.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_snowflake_notebook_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_snowsight_main_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_snowsight_workspaces_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_start_session.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_veg_details_csv_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_veg_details_table_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_view_root_depth_def_1_v2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_warehouse_edit_1.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/img/ob_warehouse_edit_2.png'
    @common_db.resources.notebook_files/en/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck01.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck02.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck03.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck04.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck05.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck06.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck07.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck08.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/en/resources/kc/notebookknowledgecheck09.py'
    @common_db.resources.notebook_files/en/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_account_overview_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_account_overview_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_account_overview_ui_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_account_overview_ui_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_admin_menu_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_artichokes_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_classify_text_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_classify_text_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_code_block_header.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_copy_clipboard.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_copy_code.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_copy_code2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_create_ff.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_create_stage.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_expand_sql.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_expand_sql2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_explore_streamlit_app.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_get_started.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_iterative_process.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_proceed_confirm.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_run_streamlit_app.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_sis_menu_option.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_streamlit_create_code.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_coco_upload_streamlit.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_complete_query_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_complete_query_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_complete_query_3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_complete_query_3_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_connect_notebook.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_connect_notebook_dialog.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_connect_notebook_dialog_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_consumption_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_consumption_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_consumption_ui_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_consumption_ui_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_cost_management_link_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_cost_management_link_1_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_create_database_dialog_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_create_stage_dialog_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_create_stage_new_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_databases_listing_page_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_databases_listing_page_2_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_databases_listing_page_3_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_gen_ai_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_gen_ai_1_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_gen_ai_1_v4.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_grant_privileges_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_json_data_extract.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_kb_table_query_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_list_command_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_load_data_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_load_data_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_load_data_3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_load_data_success_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_locate_root_depth_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_marketplace_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_marketplace_v3.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_new_features_small.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_new_stage_files.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_notebook_nav_4_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_notebook_run_options_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_object_browser_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_object_browser_2_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_object_browser_3_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_open_coco_panel.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_open_databases_page_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_open_table_details_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_parse_document_1 (1).png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_parse_document_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_pde_alpine_peaks_listing_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_query_details_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_query_history_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_root_depth_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_root_depth_add_rows_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_root_depth_zero_rows_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_root_depth_zero_rows_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_select_claude_opus_4.7.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_shutdown_and_close_lab.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_snowflake_notebook_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_snowsight_main_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_snowsight_workspaces_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_start_session.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_veg_details_csv_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_veg_details_table_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_view_root_depth_def_1_v2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_warehouse_edit_1.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/img/ob_warehouse_edit_2.png'
    @common_db.resources.notebook_files/locales/ja/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck01.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck02.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck03.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck04.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck05.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck06.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck07.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck08.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ja/resources/kc/notebookknowledgecheck09.py'
    @common_db.resources.notebook_files/locales/ja/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_account_overview_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_account_overview_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_account_overview_ui_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_account_overview_ui_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_admin_menu_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_artichokes_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_classify_text_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_classify_text_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_code_block_header.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_copy_clipboard.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_copy_code.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_copy_code2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_create_ff.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_create_stage.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_expand_sql.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_expand_sql2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_explore_streamlit_app.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_get_started.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_iterative_process.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_proceed_confirm.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_run_streamlit_app.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_sis_menu_option.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_streamlit_create_code.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_coco_upload_streamlit.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_complete_query_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_complete_query_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_complete_query_3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_complete_query_3_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_connect_notebook.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_connect_notebook_dialog.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_connect_notebook_dialog_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_consumption_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_consumption_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_consumption_ui_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_consumption_ui_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_cost_management_link_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_cost_management_link_1_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_create_database_dialog_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_create_stage_dialog_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_create_stage_new_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_databases_listing_page_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_databases_listing_page_2_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_databases_listing_page_3_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_gen_ai_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_gen_ai_1_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_gen_ai_1_v4.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_grant_privileges_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_json_data_extract.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_kb_table_query_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_list_command_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_load_data_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_load_data_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_load_data_3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_load_data_success_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_locate_root_depth_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_marketplace_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_marketplace_v3.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_new_features_small.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_new_stage_files.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_notebook_nav_4_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_notebook_run_options_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_object_browser_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_object_browser_2_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_object_browser_3_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_open_coco_panel.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_open_databases_page_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_open_table_details_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_parse_document_1 (1).png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_parse_document_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_pde_alpine_peaks_listing_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_query_details_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_query_history_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_root_depth_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_root_depth_add_rows_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_root_depth_zero_rows_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_root_depth_zero_rows_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_select_claude_opus_4.7.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_shutdown_and_close_lab.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_snowflake_notebook_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_snowsight_main_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_snowsight_workspaces_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_start_session.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_veg_details_csv_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_veg_details_table_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_view_root_depth_def_1_v2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_warehouse_edit_1.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/img/ob_warehouse_edit_2.png'
    @common_db.resources.notebook_files/locales/ko/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck01.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck02.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck03.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck04.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck05.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck06.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck07.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck08.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/ko/resources/kc/notebookknowledgecheck09.py'
    @common_db.resources.notebook_files/locales/ko/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_account_overview_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_account_overview_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_account_overview_ui_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_account_overview_ui_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_admin_menu_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_artichokes_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_classify_text_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_classify_text_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_code_block_header.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_copy_clipboard.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_copy_code.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_copy_code2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_create_ff.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_create_stage.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_expand_sql.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_expand_sql2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_explore_streamlit_app.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_get_started.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_iterative_process.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_proceed_confirm.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_run_streamlit_app.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_sis_menu_option.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_streamlit_create_code.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_coco_upload_streamlit.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_complete_query_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_complete_query_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_complete_query_3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_complete_query_3_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_connect_notebook.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_connect_notebook_dialog.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_connect_notebook_dialog_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_consumption_ui_small_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_consumption_ui_small_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_consumption_ui_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_consumption_ui_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_cost_management_link_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_cost_management_link_1_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_create_database_dialog_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_create_stage_dialog_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_create_stage_new_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_databases_listing_page_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_databases_listing_page_2_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_databases_listing_page_3_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_gen_ai_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_gen_ai_1_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_gen_ai_1_v4.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_grant_privileges_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_json_data_extract.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_kb_table_query_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_list_command_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_load_data_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_load_data_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_load_data_3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_load_data_success_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_locate_root_depth_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_marketplace_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_marketplace_v3.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_new_features_small.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_new_stage_files.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_notebook_nav_4_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_notebook_run_options_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_object_browser_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_object_browser_2_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_object_browser_3_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_open_coco_panel.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_open_databases_page_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_open_table_details_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_parse_document_1 (1).png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_parse_document_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_pde_alpine_peaks_listing_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_query_details_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_query_history_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_root_depth_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_root_depth_add_rows_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_root_depth_zero_rows_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_root_depth_zero_rows_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_select_claude_opus_4.7.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_shutdown_and_close_lab.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_snowflake_notebook_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_snowsight_main_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_snowsight_workspaces_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_start_session.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_veg_details_csv_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_veg_details_table_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_view_root_depth_def_1_v2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_warehouse_edit_1.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/img/ob_warehouse_edit_2.png'
    @common_db.resources.notebook_files/locales/zh-cn/resources/img/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck01.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck02.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck03.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck04.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck05.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck06.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck07.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck08.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/locales/zh-cn/resources/kc/notebookknowledgecheck09.py'
    @common_db.resources.notebook_files/locales/zh-cn/resources/kc/ auto_compress=false overwrite=true;
alter stage common_db.resources.notebook_files refresh;

-- Files uploaded from repo (replaces S3 sync)
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/LU_SOIL_TYPE.tsv'
    @common_db.resources.course_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/veg_plant_height.json'
    @common_db.resources.course_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/veggie_details_a_to_k_comma_opt_enclosed.csv'
    @common_db.resources.course_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/veggie_details_k_to_z_pipe.csv'
    @common_db.resources.course_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/sinppet_13.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_1.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_10.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_100.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_101.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_102.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_103.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_104.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_105.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_106.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_107.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_108.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_109.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_11.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_110.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_111.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_112.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_113.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_114.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_115.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_116.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_117.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_118.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_119.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_12.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_120.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_121.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_122.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_123.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_124.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_125.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_126.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_127.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_128.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_129.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_14.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_15.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_16.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_17.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_18.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_19.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_2.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_20.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_21.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_22.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_23.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_24.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_25.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_26.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_27.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_28.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_29.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_3.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_30.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_31.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_32.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_33.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_34.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_35.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_36.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_37.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_38.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_39.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_4.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_40.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_41.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_42.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_43.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_44.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_45.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_46.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_47.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_48.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_49.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_5.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_50.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_51.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_52.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_53.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_54.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_55.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_56.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_57.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_58.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_59.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_6.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_60.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_61.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_62.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_63.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_64.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_65.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_66.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_67.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_68.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_69.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_7.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_70.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_71.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_72.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_73.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_74.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_75.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_76.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_77.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_78.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_79.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_8.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_80.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_81.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_82.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_83.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_84.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_85.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_86.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_87.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_88.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_89.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_9.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_90.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_91.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_92.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_93.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_94.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_95.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_96.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_97.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_98.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/notebooks/assets/garden_kb/snippet_99.pdf'
    @common_db.resources.course_files/garden_kb/ auto_compress=false overwrite=true;
alter stage common_db.resources.course_files refresh;

-- Files uploaded from repo (replaces S3 sync)
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/configuration.json'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/environment.yml'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/labels.pot'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_notebooks_nav_1.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_notebooks_nav_1_v2.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_notebooks_nav_2.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_notebooks_nav_2_v2.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_role_selection.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_role_selector_1.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_role_selector_1_v2.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_workshop_configurator_app.py'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_workspace_nav_1.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_workspace_nav_2.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/ob_workspace_nav_3.png'
    @common_db.resources.ops_assets auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/es-mx/LC_MESSAGES/es.po'
    @common_db.resources.ops_assets/locales/es-mx/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/es-mx/LC_MESSAGES/labels.mo'
    @common_db.resources.ops_assets/locales/es-mx/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/fr/LC_MESSAGES/labels.mo'
    @common_db.resources.ops_assets/locales/fr/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/fr/LC_MESSAGES/labels.po'
    @common_db.resources.ops_assets/locales/fr/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/ja/LC_MESSAGES/labels.mo'
    @common_db.resources.ops_assets/locales/ja/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/ja/LC_MESSAGES/labels.po'
    @common_db.resources.ops_assets/locales/ja/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/ko/LC_MESSAGES/labels.mo'
    @common_db.resources.ops_assets/locales/ko/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/ko/LC_MESSAGES/labels.po'
    @common_db.resources.ops_assets/locales/ko/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/zh-cn/LC_MESSAGES/labels.mo'
    @common_db.resources.ops_assets/locales/zh-cn/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/streamlit/locales/zh-cn/LC_MESSAGES/labels.po'
    @common_db.resources.ops_assets/locales/zh-cn/LC_MESSAGES/ auto_compress=false overwrite=true;
alter stage common_db.resources.ops_assets refresh;

--================================================================================================
--==  Task:  Add Private DX Listing ALPINE PEAKS PUBLISHING
--================================================================================================

USE ROLE ACCOUNTADMIN;

CREATE DATABASE IF NOT EXISTS "SNOWFLAKE_SAMPLE_DATA" FROM SHARE SFC_SAMPLES."SAMPLE_DATA";
GRANT IMPORTED PRIVILEGES ON DATABASE "SNOWFLAKE_SAMPLE_DATA" TO ROLE "PUBLIC";

-- Add Private DX Listing ALPINE PEAKS PUBLISHING - EDUCATION_SANDBOX/listing/GZSNZ4XY1W 
CALL SYSTEM$ACCEPT_LEGAL_TERMS('DATA_EXCHANGE_LISTING', 'GZSNZ4XY1W');
-- Update for us-east-2 support
CREATE DATABASE IF NOT EXISTS IDENTIFIER('"ALPINE_PEAKS_PUBLISHING"') FROM SHARE IDENTIFIER('SFEDU01.AE19771."ALPINE_PEAKS_PUBLISHING_DIRECT"');

GRANT IMPORTED PRIVILEGES ON DATABASE IDENTIFIER('"ALPINE_PEAKS_PUBLISHING"') TO ROLE IDENTIFIER('"SYSADMIN"');

--================================================================================================
--==  Task:  Add WORKSHOP_CONFIGURATOR StreamLit App
--================================================================================================

use role sysadmin;
use schema common_db.resources;

copy files into @common_db.resources.ops_assets_internal from @common_db.resources.ops_assets;

-- Create the Streamlit WORKSHOP_CONFIGURATOR app in the common_db.resources schema
SET app_name_title = 'WORKSHOP_CONFIGURATOR';

CREATE OR REPLACE STREAMLIT identifier($app_name_title)
    ROOT_LOCATION = '@common_db.resources.ops_assets_internal'
    MAIN_FILE = 'ob_workshop_configurator_app.py'
    QUERY_WAREHOUSE = 'common_wh'
    TITLE = $app_name_title
    COMMENT = 'WORKSHOP_CONFIGURATOR Streamlit app';

grant usage on streamlit identifier($app_name_title) to role PUBLIC;

--================================================================================================
--==  Task:  Add common_db.resources.access_alpine_peaks_publishing_data(role STRING)
--================================================================================================

USE ROLE ACCOUNTADMIN;
use schema common_db.resources;

CREATE OR REPLACE PROCEDURE common_db.resources.access_alpine_peaks_publishing_data(role STRING)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS OWNER
AS
$$
BEGIN
    LET sql_stmt1 := 'GRANT IMPORTED PRIVILEGES ON DATABASE alpine_peaks_publishing TO ROLE ' || role || ';';
    EXECUTE IMMEDIATE (sql_stmt1);

    RETURN 'Success. Privileges to access ALPINE_PEAKS_PUBLISHING database granted to role: ' || upper(role);

EXCEPTION
    WHEN OTHER THEN
        RETURN OBJECT_CONSTRUCT('Error type', 'Other error',
                            'SQLCODE', sqlcode,
                            'SQLERRM', sqlerrm,
                            'SQLSTATE', sqlstate);
    
END;
$$
;

-- grants (needs to be given to every role!)
 grant usage on procedure common_db.resources.access_alpine_peaks_publishing_data(STRING) to role PUBLIC;

--================================================================================================
--==  Task:  Add common_db.resources.local_grader(step STRING, user STRING)
--================================================================================================

use role sysadmin;
use schema common_db.resources;
-- permissions needed 

--================================================================================================
--==  Task:  Add common_db.resources.quiz_temp(ANSWER_HASH STRING, ANSWER STRING, LAB_COMPLETE boolean)
--================================================================================================

use role sysadmin;
use schema common_db.resources;
-- grant this to public 

--================================================================================================
--==  Task:  Create ACCOUNT resource monitor
--================================================================================================
use role accountadmin;

set account_locator = (select current_account());
set resource_monitor_name = (select 'ACTMGT_RM_' || $account_locator);

create or replace resource monitor identifier($resource_monitor_name) with
  credit_quota = 1700
  FREQUENCY = NEVER -- never reset the RM
  START_TIMESTAMP = IMMEDIATELY
 TRIGGERS 
 ON 100 PERCENT DO SUSPEND 
 ON 25 PERCENT DO NOTIFY 
 ON 50 PERCENT DO NOTIFY 
 ON 75 PERCENT DO NOTIFY;
  
ALTER ACCOUNT SET RESOURCE_MONITOR = $resource_monitor_name;

alter account set STATEMENT_TIMEOUT_IN_SECONDS = 14440;

--================================================================================================
--==  Task:  Admin Utilities
--================================================================================================
use role accountadmin; 

-- create admin database and schema
create database if not exists admin_db;
create schema if not exists admin_db.util;

use admin_db.util;

create or replace procedure sp_array_assign_wh_to_user_resource_mon()
returns string null
language javascript
strict
as
$$
    var accountName = "";
    var currentDate = "";
    
    var allWarehouses_queryId = snowflake.execute({sqlText: "show warehouses;"}).getQueryId();
    

    var query_unassigned = `select *
                            from table(result_scan('`+allWarehouses_queryId+`')) vw
                            where vw."resource_monitor" = 'null';`
    
    var unnassigned_results = snowflake.execute({sqlText: query_unassigned});

    while (unnassigned_results.next())  {

        var warehouse_name = unnassigned_results.getColumnValue(1);
        var warehouse_autoSuspendTime = unnassigned_results.getColumnValue(12);
        
        var query_history =    `SELECT USER_NAME
                        FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
                        WHERE EXECUTION_STATUS = 'SUCCESS'
                        AND START_TIME > DATEADD( day, -2, current_timestamp() )
                        AND QUERY_TYPE = 'CREATE'
                        AND regexp_like(UPPER(REPLACE(QUERY_TEXT,'\n')),'(.*)CREATE(.*)WAREHOUSE(.*)` + warehouse_name + `(.*).*;*');`;
        
        var createWH_results = snowflake.execute({sqlText: query_history});

        var userName = "";
        
        while (createWH_results.next())  {
            userName = createWH_results.getColumnValue(1);
        }

        if (accountName == "")
        {
            var accountNameResults = snowflake.execute({sqlText: "select current_account();"});
            while (accountNameResults.next()) {
                accountName = accountNameResults.getColumnValue(1);
            }
        }
        
        if (userName == "")
            continue;

        //Find ResourceMonitor with that students name
        var ResourceMonitorName = "";
        var resourceMonitor_results = snowflake.execute({sqlText: "show resource monitors like '%" + userName + "%'"});
        while (resourceMonitor_results.next())  {
           
            ResourceMonitorName = resourceMonitor_results.getColumnValue(1);
        }

        //If no resourceMonitor found, then make one
        if (ResourceMonitorName == ""){
            ResourceMonitorName = userName + `_` + accountName + `_DAILY_RM`;
            var rm_ddl_command = `CREATE RESOURCE MONITOR "` + ResourceMonitorName + `" WITH 
                                  CREDIT_QUOTA = 100
                                  FREQUENCY = 'DAILY'
                                  START_TIMESTAMP = 'IMMEDIATELY'
                                  END_TIMESTAMP = null
                                  NOTIFY_USERS = (SNOWACE)
                                  TRIGGERS 
                                  ON 100 PERCENT DO SUSPEND
                                  ON 75 PERCENT DO NOTIFY;`;

            snowflake.execute({sqlText: rm_ddl_command})
        }
       
        snowflake.execute({sqlText: `alter warehouse ` + warehouse_name + ` set resource_monitor = ` + ResourceMonitorName});
    }
    
    //TODO: ReturnArray
    return "sp_array_assign_wh_to_user_resource_mon() Successful!";
$$;

create or replace task admin_db.util.assign_wh_to_user_resource_mon
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    SCHEDULE = 'USING CRON 0 * * * * UTC' --Every hour
  as
    call admin_db.util.sp_array_assign_wh_to_user_resource_mon();

--Turn on the schedule. By default they are suspended
alter task admin_db.util.assign_wh_to_user_resource_mon suspend;

use role accountadmin;
use admin_db.util;
create or replace procedure admin_db.util.sp_suspend_all_tasks()
returns string null
language javascript
strict
as
$$ 
    var showTasks_queryId = snowflake.execute({sqlText: "show tasks in account;"}).getQueryId();
    
    var sqlCommand = `SELECT 'ALTER TASK ' || f.value || ' SUSPEND;'`
    sqlCommand +=    ` from table(result_scan('`+showTasks_queryId+`')), table(flatten("predecessors")) f`
    sqlCommand +=    ` WHERE "owner" NOT LIKE UPPER('ACCOUNTADMIN') AND "state" LIKE 'started' and array_size("predecessors") > 0` 
    sqlCommand +=    ` union all `
    sqlCommand +=    ` select 'ALTER TASK ' || "database_name" || '.' || "schema_name" || '.' || "name" || ' SUSPEND;'`
    sqlCommand +=    ` from table(result_scan('`+showTasks_queryId+`'))`
    sqlCommand +=    ` WHERE "owner" NOT LIKE UPPER('ACCOUNTADMIN') AND "state" LIKE 'started';`                     
                           
    cmd1_dict = {sqlText: sqlCommand};
    stmt = snowflake.createStatement(cmd1_dict);
    rs = stmt.execute();
    
    var returnValue = 'No tasks to be suspended.';
    
    while (rs.next())  {
      try {
            cmd2_dict = {sqlText: rs.getColumnValue(1)};
            stmtEx = snowflake.createStatement(cmd2_dict);
            stmtEx.execute();
            returnValue += rs.getColumnValue(1) + "\n";
      } catch(err) { 
            returnValue = "Error: " + err.message + "\n";
      }

    }
      
    //TODO: ReturnArray
    return returnValue;
$$;

create or replace task admin_db.util.suspend_all_tasks
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    SCHEDULE = 'USING CRON 0 0 * * 6 America/Los_Angeles' --Every Saturday at 12:00 AM
  as
    call admin_db.util.sp_suspend_all_tasks();

--Turn on the schedule. By default they are suspended
alter task admin_db.util.suspend_all_tasks resume;

use role accountadmin;
use admin_db.util;
create or replace procedure admin_db.util.sp_suspend_all_alerts()
returns string null
language javascript
strict
as
$$ 
    var showAlerts_queryId = snowflake.execute({sqlText: "show alerts in account;"}).getQueryId();
    
    var sqlCommand = `select 'ALTER ALERT ' || "database_name" || '.' || "schema_name" || '.' || "name" || ' SUSPEND;'`
    sqlCommand +=    ` from table(result_scan('`+showAlerts_queryId+`')) f`
    sqlCommand +=    ` WHERE "owner" NOT LIKE UPPER('ACCOUNTADMIN') AND "state" LIKE 'started';`                     
                           
    cmd1_dict = {sqlText: sqlCommand};
    stmt = snowflake.createStatement(cmd1_dict);
    rs = stmt.execute();
    
    var returnValue = 'Suspended alerts: ';
    
    while (rs.next())  {
      try {
            cmd2_dict = {sqlText: rs.getColumnValue(1)};
            stmtEx = snowflake.createStatement(cmd2_dict);
            stmtEx.execute();
            returnValue += rs.getColumnValue(1) + "\n";
      } catch(err) { 
            returnValue = "Error: " + err.message + "\n";
      }

    }
      
    //TODO: ReturnArray
    return returnValue;
$$;

create or replace task admin_db.util.suspend_all_alerts
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    SCHEDULE = 'USING CRON 0 0 * * 6 America/Los_Angeles' --Every Saturday at 12:00 AM
  as
    call admin_db.util.sp_suspend_all_alerts();

--Turn on the schedule. By default they are suspended
alter task admin_db.util.suspend_all_alerts resume;

use role accountadmin;
use admin_db.util;
create or replace procedure admin_db.util.sp_suspend_all_dynamictables()
returns string null
language javascript
strict
as
$$ 
    var showDTs_queryId = snowflake.execute({sqlText: "SHOW DYNAMIC TABLES IN ACCOUNT;"}).getQueryId();
    
    var sqlCommand = `select 'ALTER DYNAMIC TABLE ' || "database_name" || '.' || "schema_name" || '.' || "name" || ' SUSPEND;'`
    sqlCommand +=    ` from table(result_scan('`+showDTs_queryId+`')) f`
    sqlCommand +=    ` WHERE "owner" NOT LIKE UPPER('ACCOUNTADMIN') AND "scheduling_state" NOT LIKE 'SUSPENDED';`                     
                           
    cmd1_dict = {sqlText: sqlCommand};
    stmt = snowflake.createStatement(cmd1_dict);
    rs = stmt.execute();
    
    var returnValue = 'Suspended dynamic tables: ';
    
    while (rs.next())  {
      try {
            cmd2_dict = {sqlText: rs.getColumnValue(1)};
            stmtEx = snowflake.createStatement(cmd2_dict);
            stmtEx.execute();
            returnValue += rs.getColumnValue(1) + "\n";
      } catch(err) { 
            returnValue = "Error: " + err.message + "\n";
      }

    }
      
    //TODO: ReturnArray
    return returnValue;
$$;

create or replace task admin_db.util.suspend_all_dynamictables
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    SCHEDULE = 'USING CRON 0 0 * * 6 America/Los_Angeles' --Every Saturday at 12:00 AM
  as
    call admin_db.util.sp_suspend_all_dynamictables();

--Turn on the schedule. By default they are suspended
alter task admin_db.util.suspend_all_dynamictables resume;

use role accountadmin;
use admin_db.util;
-- Stored procedure execution error: Unsupported statement type 'SHOW COMPUTE_POOL' NOT SUPPORTED YET.
create or replace procedure admin_db.util.sp_suspend_all_computepools()
returns string null
language javascript
strict
as
$$ 
    var show_queryId = snowflake.execute({sqlText: "show compute pools in account"}).getQueryId();
    
    var sqlCommand = `select  'ALTER COMPUTE POOL ' || "name" || ' STOP ALL;'`
    sqlCommand +=    ` from table(result_scan('`+show_queryId+`'))`
    sqlCommand +=    ` WHERE "state" NOT LIKE 'SUSPENDED'`
    sqlCommand +=    ` union all `
    sqlCommand +=    ` select  'ALTER COMPUTE POOL ' || "name" || ' SUSPEND;'`
    sqlCommand +=    ` from table(result_scan('`+show_queryId+`'));`                
                           
    cmd1_dict = {sqlText: sqlCommand};
    stmt = snowflake.createStatement(cmd1_dict);
    rs = stmt.execute();
    
    var returnValue = 'No compute pools to be suspended.';
    
    while (rs.next())  {
      try {
            cmd2_dict = {sqlText: rs.getColumnValue(1)};
            stmtEx = snowflake.createStatement(cmd2_dict);
            stmtEx.execute();
            returnValue += rs.getColumnValue(1) + "\n";
      } catch(err) { 
            returnValue = "Error: " + err.message + "\n";
      }

    }
      
    return returnValue;
$$;

create or replace task admin_db.util.suspend_all_computepools
  USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
  SCHEDULE = 'USING CRON 0 0 * * 6 America/Los_Angeles' --Every Saturday at 12:00 AM
  AS
    EXECUTE IMMEDIATE
    $$
        BEGIN
            LET msg STRING DEFAULT 'success ';
            LET res RESULTSET := (show compute pools in account);
            LET cur CURSOR FOR res;
            FOR row_variable IN cur DO
                if (row_variable."state" not like '%SUSPENDED%') then 
                    LET stop_cmd := 'ALTER COMPUTE POOL ' || row_variable."name" || ' STOP ALL;';
                    execute immediate stop_cmd;
                end if;
                LET suspend_cmd := 'ALTER COMPUTE POOL ' || row_variable."name" || ' SUSPEND;';
                execute immediate suspend_cmd;        
            END FOR;
            return msg;
        END;
    $$;

-- Turn on the schedule. By default they are suspended
alter task admin_db.util.suspend_all_computepools resume;
--

-- Alter all PERSON users to MINS_TO_BYPASS_MFA to 1440 every 24hrs
CREATE OR REPLACE TASK ADMIN_DB.UTIL.MFA_USERS_BYPASS
    SCHEDULE = '23 HOURS'
    USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    AS
EXECUTE IMMEDIATE $$
DECLARE
    user_cursor RESULTSET;
    user_name STRING;
    show_qid STRING;
BEGIN
    SHOW USERS;
    show_qid := LAST_QUERY_ID();
    user_cursor := (SELECT "name" AS USERNAME FROM TABLE(RESULT_SCAN(:show_qid)) WHERE "disabled" = FALSE AND "type" = 'PERSON');
    FOR user_record IN user_cursor DO
        user_name := user_record.USERNAME;
        ALTER USER identifier(:user_name) SET MINS_TO_BYPASS_MFA = 1440;
    END FOR;
END;
$$;

ALTER TASK ADMIN_DB.UTIL.MFA_USERS_BYPASS RESUME;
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

--================================================================================================
--==  Task:  Drop edmgt_wh
--================================================================================================

drop warehouse edmgt_wh;

-- ─── Assessment Exam Setup ────────────────────────────────────────────
USE ROLE SYSADMIN;
USE WAREHOUSE spt_exam_wh;
CREATE COMPUTE POOL IF NOT EXISTS SPT_EXAM_POOL
  MIN_NODES = 1
  MAX_NODES = 1
  INSTANCE_FAMILY = CPU_X64_XS;
-- Set up Dora integration
USE ROLE ACCOUNTADMIN;

CREATE DATABASE IF NOT EXISTS ADMIN_DB;
CREATE SCHEMA IF NOT EXISTS ADMIN_DB.NETWORK;

CREATE OR REPLACE NETWORK RULE ADMIN_DB.NETWORK.PYPI_RULE
    MODE = EGRESS
    TYPE = HOST_PORT
    VALUE_LIST = ('pypi.org', 'pypi.python.org', 'pythonhosted.org', 'files.pythonhosted.org');

CREATE API INTEGRATION IF NOT EXISTS DORA_API_INTEGRATION
    api_provider = aws_api_gateway
    api_aws_role_arn = 'arn:aws:iam::321463406630:role/snowflakeLearnerAssumedRole'
    enabled = true
    api_allowed_prefixes = ('https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora');

CREATE EXTERNAL ACCESS INTEGRATION IF NOT EXISTS PYPI_ACCESS_INTEGRATION
    allowed_network_rules = (ADMIN_DB.NETWORK.PYPI_RULE)
    enabled = true;

GRANT USAGE ON INTEGRATION DORA_API_INTEGRATION TO ROLE SYSADMIN;
GRANT USAGE ON INTEGRATION PYPI_ACCESS_INTEGRATION TO ROLE SYSADMIN;

USE ROLE SYSADMIN;

CREATE OR REPLACE EXTERNAL FUNCTION SPT_CERT.DATA.GREETING(
    email varchar,
    firstname varchar,
    middlename varchar,
    lastname varchar
)
returns variant
api_integration = DORA_API_INTEGRATION
context_headers = (
    current_timestamp,
    current_account,
    current_statement,
    current_account_name
)
as 'https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora/greeting'
;

CREATE OR REPLACE EXTERNAL FUNCTION SPT_CERT.DATA.GRADER(
      step varchar
    , passed boolean
    , actual integer
    , expected integer
    , description varchar)
returns variant
api_integration = dora_api_integration 
context_headers = (current_timestamp, current_account, current_statement, current_account_name) 
as 'https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora/grader'
; 

--Grant Permissions - Streamlit App must already exist
