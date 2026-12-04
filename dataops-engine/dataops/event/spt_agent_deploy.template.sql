-- Set up objects for use by the agent. 
use role securityadmin;

-- create new role for SPT_INTELLIGENCE 
create or replace role SPT_INTEL_RL;
grant role SPT_INTEL_RL to role SYSADMIN;

use role sysadmin;
create or replace warehouse SPT_INTEL_WH;
grant usage on warehouse spt_intel_wh to role SPT_INTEL_RL;

--- Create the basic objects and services associated with SPT_INTELLIGENCE.

CREATE or replace DATABASE spt_intelligence;
CREATE or replace SCHEMA spt_intelligence.agents;
CREATE or replace SCHEMA spt_intelligence.tools;

-- use this for the agent for now so it appears in SI 
CREATE DATABASE IF NOT EXISTS snowflake_intelligence;
CREATE SCHEMA IF NOT EXISTS snowflake_intelligence.agents;

-- grants 
GRANT USAGE ON database spt_intelligence TO ROLE SPT_INTEL_RL;
GRANT USAGE ON schema spt_intelligence.AGENTS TO ROLE SPT_INTEL_RL;
GRANT USAGE ON schema spt_intelligence.TOOLS TO ROLE SPT_INTEL_RL;
GRANT USAGE ON database snowflake_intelligence TO ROLE SPT_INTEL_RL;
GRANT USAGE ON schema snowflake_intelligence.AGENTS TO ROLE SPT_INTEL_RL;


-- Agent creation permissions
use role ACCOUNTADMIN;
GRANT CREATE AGENT ON SCHEMA spt_intelligence.agents TO ROLE SYSADMIN;
GRANT CREATE AGENT ON SCHEMA snowflake_intelligence.agents TO ROLE SYSADMIN;

GRANT DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER TO ROLE SYSADMIN;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER TO ROLE SPT_INTEL_RL;

GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE SYSADMIN;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE SPT_INTEL_RL;

-- Create the QUERY HISTORY cortex analyst service.
use role SYSADMIN;

CREATE DATABASE IF NOT EXISTS spt_intelligence;
use schema spt_intelligence.tools;

CREATE OR REPLACE VIEW query_monitoring_view AS
SELECT 
    query_id, 
    query_text, 
    error_message, 
    user_name, 
    start_time,
    end_time,
    total_elapsed_time,
    execution_status 
FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY(
    END_TIME_RANGE_START => DATEADD(days, -5, CURRENT_TIMESTAMP),
    END_TIME_RANGE_END => CURRENT_TIMESTAMP,
    RESULT_LIMIT => 10000
))
-- adding this clause seems to restrict to only your queries...
WHERE UPPER(user_name) = UPPER(CURRENT_USER());

CREATE OR REPLACE SEMANTIC VIEW query_analysis_semantic_view
TABLES (
    queries AS query_monitoring_view PRIMARY KEY (query_id)
)
FACTS (
    queries.query_id_fact AS query_id
        WITH SYNONYMS = ('query identifier', 'query number')
        COMMENT = 'Unique identifier for each query',
    queries.query_text_fact AS query_text
        WITH SYNONYMS = ('sql text', 'query statement')
        COMMENT = 'The SQL text of the executed query',
    queries.error_message_fact AS error_message
        WITH SYNONYMS = ('error details', 'failure reason')
        COMMENT = 'Error message if query failed'
)
DIMENSIONS (
    queries.user_name AS user_name
        WITH SYNONYMS = ('username', 'executed by')
        COMMENT = 'User who executed the query',
    queries.execution_status AS execution_status
        WITH SYNONYMS = ('query status', 'result status')
        COMMENT = 'Status of query execution',
    queries.execution_date AS DATE(start_time)
        WITH SYNONYMS = ('run date', 'query date')
        COMMENT = 'Date when query was executed',
    queries.start_time AS start_time
        WITH SYNONYMS = ('execution time', 'run time')
        COMMENT = 'Timestamp when query started'
)
METRICS (
    queries.total_queries AS COUNT(*)
        WITH SYNONYMS = ('query count', 'number of queries')
        COMMENT = 'Total number of queries',
    queries.successful_queries AS COUNT(CASE WHEN execution_status = 'SUCCESS' THEN 1 END)
        COMMENT = 'Number of successful queries',
    queries.failed_queries AS COUNT(CASE WHEN execution_status != 'SUCCESS' THEN 1 END)
        COMMENT = 'Number of failed queries',
    queries.error_count AS COUNT(CASE WHEN error_message IS NOT NULL THEN 1 END)
        COMMENT = 'Number of queries with errors'
)
COMMENT = 'Semantic view for analyzing query history and performance monitoring by user';  

--- Grants and Permissions
 
use role ACCOUNTADMIN;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE SYSADMIN;
GRANT SELECT ON spt_intelligence.tools.query_monitoring_view TO ROLE SYSADMIN;
GRANT USAGE ON SCHEMA spt_intelligence.tools TO ROLE SYSADMIN;

GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE SPT_INTEL_RL;
GRANT SELECT ON spt_intelligence.tools.query_monitoring_view TO ROLE SYSADMIN;
GRANT SELECT ON spt_intelligence.tools.query_monitoring_view TO ROLE SPT_INTEL_RL;
GRANT USAGE ON SCHEMA spt_intelligence.tools TO ROLE SYSADMIN;
GRANT USAGE ON SCHEMA spt_intelligence.tools TO ROLE SPT_INTEL_RL;

use role sysadmin;
GRANT SELECT ON query_monitoring_view TO ROLE spt_intel_rl;
GRANT SELECT ON query_analysis_semantic_view TO ROLE spt_intel_rl;


-- create the required internal stages

--- SPT SLIDES STAGE
use role sysadmin;
use schema spt_intelligence.tools;

create or replace stage spt_intelligence.tools.resources
    directory = (enable = true)
    encryption = (type = 'snowflake_sse');

--- SPT NOTEBOOKS STAGE

create or replace stage spt_intelligence.tools.completed_notebooks
    directory = (enable = true)
    encryption = (type = 'snowflake_sse');

--- SPT FAQ STAGE
create or replace stage spt_intelligence.tools.faqs
    directory = (enable = true)
    encryption = (type = 'snowflake_sse');  


-- Files uploaded from repo (replaces S3 sync)
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_1_interacting_with_snowflake.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_2_identity_and_access.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_3_database_object_hierarchy.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_4_tables_datatypes_loading_data.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_5_warehouses_and_context.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_6_load_wizard_marketplace.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_7_check_your_code.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_8_stages_and_semi_structured_data.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ob_lab_9_unstructured_data_cortex_llm_functions.ipynb'
    @spt_intelligence.tools.resources/SPT_BADGER02_COMPLETED_NOTEBOOK_SET/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/spt_faq.csv'
    @spt_intelligence.tools.resources auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/agent_resources/standard_spt_slides_25L22.pdf'
    @spt_intelligence.tools.resources auto_compress=false overwrite=true;
alter stage spt_intelligence.tools.resources refresh;


-- CREATE CKE Documentation in Marketplace

use role accountadmin;
CALL SYSTEM$ACCEPT_LEGAL_TERMS('DATA_EXCHANGE_LISTING', 'GZSTZ67BY9OQ4');
create DATABASE IF NOT EXISTS IDENTIFIER('"SNOWFLAKE_DOCUMENTATION"') FROM LISTING IDENTIFIER('"GZSTZ67BY9OQ4"');

---- Add grants and then validate the CKE Snowflake docs service.

use role accountadmin;
GRANT IMPORTED PRIVILEGES ON DATABASE SNOWFLAKE_DOCUMENTATION TO ROLE SYSADMIN;
GRANT IMPORTED PRIVILEGES ON DATABASE SNOWFLAKE_DOCUMENTATION TO ROLE SPT_INTEL_RL;


--- Create the Cortex Search service for SLIDES.

use role sysadmin;
use schema spt_intelligence.tools;

-- Cortex Search service for SLIDES

-- Create a table with the raw parsed output from each PDF.
-- I guess we don't need fine grained chunking as we are not needing to direct to specific slides 

CREATE OR REPLACE TABLE spt_slides_chunks_table AS
select
        relative_path,
        size,
        file_url,
        build_scoped_file_url(@resources, relative_path) as scoped_file_url,
        TO_VARCHAR(AI_PARSE_DOCUMENT(
                TO_FILE('@resources',
                relative_path),
                {'mode': 'OCR'}
            ):content) as full_text,
        SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(
        -- we may need to tweak this or chunk on a slide by slide basis 
        full_text, 'markdown', 1800, 200)
        as chunk
    from directory(@resources);
    
-- Step: Create the Cortex Search Service on the extracted PDF content
CREATE OR REPLACE 
CORTEX SEARCH SERVICE spt_slides_search_service
ON full_text
WAREHOUSE = spt_intel_wh
TARGET_LAG = '7 days'
AS (
    SELECT
        relative_path,
        size,
        file_url,
        full_text,
        chunk
    FROM spt_slides_chunks_table
);

-- grant usage on this to the spt_intel_rl
-- SYSADMIN owns it 
grant usage on cortex search service spt_slides_search_service to role spt_intel_rl;

-- Create the Cortex Search service for **COMPLETED NOTEBOOKS**.

use role sysadmin;
use schema spt_intelligence.tools;

-- Cortex Search service for COMPLETED NOTEBOOKS
CREATE OR REPLACE FILE FORMAT my_ipynb_format
TYPE = 'JSON';

create or replace table spt_completed_notebooks_chunks_table as
WITH notebook_content AS (
    SELECT
        METADATA$FILENAME AS relative_path,
        -- This is the only line that changes in this CTE
        LISTAGG(c.value:source::VARCHAR, '\n\n') WITHIN GROUP (ORDER BY c.index) AS full_text
    FROM
        @completed_notebooks (FILE_FORMAT => 'my_ipynb_format') f,
        LATERAL FLATTEN(input => f.$1:cells) c
    GROUP BY
        METADATA$FILENAME
)
SELECT
    d.relative_path,
    d.size,
    d.file_url,
    build_scoped_file_url(@completed_notebooks, d.relative_path) AS scoped_file_url,
    nc.full_text,
    SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(
        nc.full_text, 'markdown', 1800, 100
    ) AS chunk
FROM
    directory(@completed_notebooks) d
JOIN
    notebook_content nc ON d.relative_path = nc.relative_path;


-- FULL TEXT service
CREATE OR REPLACE CORTEX SEARCH SERVICE spt_notebooks_search_service
ON full_text
WAREHOUSE = 'SPT_INTEL_WH'
TARGET_LAG = '7 days'
AS (
    SELECT
        relative_path,
        size,
        file_url,
        full_text,
        chunk
    FROM spt_completed_notebooks_chunks_table
);

grant usage on cortex search service spt_notebooks_search_service to role spt_intel_rl;

-- Create the Cortex Search service for **FAQS**.

use role sysadmin;
use schema spt_intelligence.tools;

-- Cortex Search service for FAQS

CREATE OR REPLACE TABLE spt_faq_chunks_table AS
select
        relative_path,
        size,
        file_url,
        build_scoped_file_url(@faqs, relative_path) as scoped_file_url,
        TO_VARCHAR(AI_PARSE_DOCUMENT(
                TO_FILE('@faqs',
                relative_path),
                {'mode': 'OCR'}
            ):content) as full_text,
        SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(
        -- we may need to tweak this or chunk on a slide by slide basis 
        full_text, 'markdown', 1800, 200)
        as chunk
    from directory(@faqs);


    
-- Create the Cortex Search Service on the extracted PDF content
CREATE OR REPLACE 
CORTEX SEARCH SERVICE spt_faq_search_service
ON full_text
WAREHOUSE = spt_intel_wh
TARGET_LAG = '7 days'
AS (
    SELECT
        relative_path,
        size,
        file_url,
        full_text,
        chunk
    FROM spt_faq_chunks_table
);


grant usage on cortex search service spt_faq_search_service to role spt_intel_rl;

--- Create the Agent

use role sysadmin; 
use schema SNOWFLAKE_INTELLIGENCE.agents;

CREATE OR REPLACE AGENT SPT_DOCUMENTATION_AND_LAB_ASSISTANT
  COMMENT = 'This has all the Snowflake Documentation and will be useful for students to ask questions about topics in the class and questions 
             about labs and provided background and potential solutions to errors when running labs. 
             It can work in conjunction with the other search services for the query history errors.'
  PROFILE = '{"display_name": "SPT Lab Assistant", "avatar":  "irish_style.png", "color": "blue"}'
  FROM SPECIFICATION
  $$
  models:
    orchestration: claude-sonnet-4-5

  #orchestration:
  #  budget:
  #    seconds: 30
  #    tokens: 16000

  instructions:
    response: "You will respond in a friendly but concise manner"
    orchestration: " For common questions about the class refer to spt_faq_search_service. 
                     For Snowflake functionality questions consider using the documentation via the SNOWFLAKE_DOCUMENTATION CKE service. 
                     For questions about what the instructors presented in the lecture portion of the class (there is a lecture and lab for each section) 
                     use spt_slides_search_service. spt_notebooks_search_service contains the full set of 9 notebooks for the class with all the exercises completed successfully 
                     - you can refer to this to answer questions students have if they are stuck in trying to complete an exercise. 
                     The cortex analyst service QUERY_ANALYSIS_SEMANTIC_VIEW contains the last 5 days worth of queries and you should call it 
                     specifying the name of the specific user to get only their queries 
                     - and use this to help guide the student in doing things such as correcting errors or improving their queries 
                     (cross-reference with spt_notebooks_search_service as needed as that contains examples of correctly completed lab exercise code)."
    system: "Set rules for how the agent should sound and respond to users. 
             Please read the question carefully as you may need to find the information from multiple cortex search services. 
             This agent is trying to help students with labs and Snowflake feature questions. 
             Focus on answering the question as their current user i.e their animal name as you will be checking their query history for errors and 
             cross-referencing the notebook documentation and slides to provided them assistance."
    sample_questions:
      - question: "I'm late to join this class and people have started on the exercises and I'm lost and not sure where to begin?"
      - question: "In one of the lectures the instructor spoke about the agenda for the day. Please remind me of this."
      - question: "Do any of the labs focus on Cortex services?"
      - question: "Please point me to the latest documentation on all the Snowflake Cortex features."
      - question: "I'm feeling quite overwhelmed by the amount of content in this class. What can I do?"
      - question: "What is the recommended amount of time allocated to each lab? Please provide this in a bulleted list."
      - question: "I'm having trouble with some of the SQL queries in the labs. Can you review my queries that you have access to and help me?"
        

  tools:
    - tool_spec:
        type: "cortex_search"
        name: "SNOWFLAKE_DOCUMENTATION"
        description: "This has all the Snowflake Documentation and will be useful for students to ask questions about topics in the class and question 
                      about labs and provided background and potential solutions to errors when running labs."
    - tool_spec:
        type: "cortex_analyst_text_to_sql"
        name: "QUERY_ANALYSIS_SEMANTIC_VIEW"
        description: "This brings back the query history information that may be used for this particular user in helping any questions related to the labs 
                      and any issues they may experience. It can be used to help identify an error that they had."
    - tool_spec:
        type: "cortex_search"
        name: "SPT_SLIDES_SEARCH_SERVICE"
        description: "This Cortex Search service contains all materials for the class, including:
                      The main presentation slides for the Snowflake Platform class.
                      Instructions on how to generate the labs using a workshop configurator.
                      Slides corresponding to the Snowflake features associated with the lab notebooks.
                      Additional information on Snowflake certification, professional services, and honorable mentions."  
    - tool_spec:
        type: "cortex_search"
        name: "SPT_NOTEBOOKS_SEARCH_SERVICE"
        description: "This cortex search service can reference all of the 9 labs that the students will be using.
                      If there is a question on a lab or there is a question on an error then this information on the labs could help with troubleshooting.
                      The notebooks that are referenced were run and completed successfully by a user named BADGER02, and the notebook output has not been removed.
                      All the answers to questions and quizzes are correct, and code required to be entered/completed by users is included.
                      So you can refer to this to answer questions other students may have about lab exercises - you can use it to look ahead. 
                      Don't just give them the entire answer to a question at first pass but offer suggestions to help them understand the question.
                      Only if they keep failing with this then offer the solution."    
    - tool_spec:
        type: "cortex_search"
        name: "SPT_FAQ_SEARCH_SERVICE"
        description: "This Cortex Search service contains common questions asked in the Snowflake Platform Training (SPT) class.
                      We have compiled these questions along with validated responses from the Snowflake instructor delivery team."                       

  tool_resources:
    SNOWFLAKE_DOCUMENTATION:
      name: "snowflake_documentation.shared.CKE_SNOWFLAKE_DOCS_SERVICE"
      max_results: "6"
      title_column: "document_title"
      id_column: "source_url"
      
    QUERY_ANALYSIS_SEMANTIC_VIEW:
      semantic_view: "spt_intelligence.tools.query_analysis_semantic_view"
      execution_environment: 
        type: "warehouse"
        warehouse: "SPT_INTEL_WH"
        query_timeout: 60
    
    SPT_SLIDES_SEARCH_SERVICE:
      name: "spt_intelligence.tools.spt_slides_search_service"
      max_results: "6"

    SPT_NOTEBOOKS_SEARCH_SERVICE:
      name: "spt_intelligence.tools.spt_notebooks_search_service"
      max_results: "6"

    SPT_FAQ_SEARCH_SERVICE:
      name: "spt_intelligence.tools.spt_faq_search_service"
      max_results: "6"      
      
  $$;

GRANT USAGE ON AGENT snowflake_intelligence.AGENTS.SPT_DOCUMENTATION_AND_LAB_ASSISTANT TO ROLE SPT_INTEL_RL;


--- FINAL STEPS

-- this may need to be set if you choose a specific model....
use role accountadmin;
ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION ='ANY_REGION';

--- Grant the SPT_INTEL_RL role to all animal and instructor users.
use role sysadmin;

CREATE OR REPLACE PROCEDURE spt_intelligence.tools.grant_agent_to_users()
RETURNS STRING
LANGUAGE SQL
EXECUTE AS caller
AS
$$
DECLARE

    c1 CURSOR FOR 
        SELECT 
            ARRAY_CONTAINS(UPPER(?)::VARIANT, 
                STRTOK_TO_ARRAY(listagg("name" ,'|'),'|'))            
                FROM TABLE(RESULT_SCAN(?));
                
    c2 CURSOR FOR 
        SELECT "name" FROM TABLE(RESULT_SCAN(?))
        WHERE "name" not in (
            'BWARREN_SFC'
            , 'EFRON_SFC'
            , 'KTERADA_SFC'
            , 'SNOWFLAKE'
            , 'SNOWACE'
            , 'DATAOPS_SERVICE_ADMIN'
        );

    q2 STRING;
    check_result2 BOOLEAN;
    
BEGIN    

    -- passed validation, now do the work
    EXECUTE IMMEDIATE 'SHOW USERS';
    OPEN c2 using (LAST_QUERY_ID());    
    
    FOR record IN c2 DO

        -- grant the role containing AGENT access to each instructor/animal user
        q2 := 'grant ROLE SPT_INTEL_RL TO ROLE ' || record."name" || '_learner_rl;';
        
        EXECUTE IMMEDIATE :q2;    

    END FOR;
    
    RETURN 'Granted role SPT_INTEL_RL to users.';
END;
$$;

use role accountadmin;
call spt_intelligence.tools.grant_agent_to_users();

