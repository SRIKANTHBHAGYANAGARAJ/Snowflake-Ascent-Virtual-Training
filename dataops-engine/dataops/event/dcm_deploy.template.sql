-- DCM Project Deployment
-- Deploys declarative infrastructure via EXECUTE DCM PROJECT.
-- This script is executed by the DOL /dataops runner.

-- ── DCM infrastructure (idempotent) ──────────────────────────────────────────
USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS DOL_DCM;
CREATE SCHEMA IF NOT EXISTS DOL_DCM.PROJECTS;
CREATE SCHEMA IF NOT EXISTS DOL_DCM.STAGES;
CREATE STAGE IF NOT EXISTS DOL_DCM.STAGES.DEFINITIONS
    ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE')
    DIRECTORY = (ENABLE = TRUE);
CREATE DCM PROJECT IF NOT EXISTS DOL_DCM.PROJECTS.COURSE_SPT;

-- ── Prerequisites for serverless tasks ───────────────────────────────────────
USE ROLE ACCOUNTADMIN;
GRANT EXECUTE MANAGED TASK ON ACCOUNT TO ROLE SYSADMIN;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE SYSADMIN;
USE ROLE SYSADMIN;

-- ── RBAC: hide DCM artifacts from learner roles ─────────────────────────────
REVOKE ALL PRIVILEGES ON DATABASE DOL_DCM FROM ROLE PUBLIC;

-- ── Upload DCM definitions to stage ─────────────────────────────────────────
PUT file:///{{ env.CI_PROJECT_DIR }}/dataops/event/dcm/manifest.yml
    @DOL_DCM.STAGES.DEFINITIONS/SPT/ auto_compress=false overwrite=true;
PUT file:///{{ env.CI_PROJECT_DIR }}/dataops/event/dcm/sources/definitions/*.sql
    @DOL_DCM.STAGES.DEFINITIONS/SPT/sources/definitions/ auto_compress=false overwrite=true;

-- ── Deploy DCM project ──────────────────────────────────────────────────────
EXECUTE DCM PROJECT DOL_DCM.PROJECTS.COURSE_SPT
  DEPLOY
  USING (
    EVENT_DATABASE => '{{ env.EVENT_DATABASE }}',
    EVENT_SCHEMA => '{{ env.EVENT_SCHEMA }}',
    SIS_APP_NAME => '{{ env.SIS_APP_NAME }}',
    DX_ADMIN_USER => '{{ env.DX_ADMIN_USER }}'
  )
FROM
  '@DOL_DCM.STAGES.DEFINITIONS/SPT/';
