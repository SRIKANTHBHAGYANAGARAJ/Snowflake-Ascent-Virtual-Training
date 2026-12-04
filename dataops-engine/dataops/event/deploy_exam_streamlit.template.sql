USE ROLE SYSADMIN;

-- Files uploaded from repo (replaces S3 sync)
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/LC_MESSAGES/labels.mo'
    @spt_cert.public.exam_files/locales/cn/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/LC_MESSAGES/labels.po'
    @spt_cert.public.exam_files/locales/cn/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/examdata.yaml'
    @spt_cert.public.exam_files/locales/cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/results_fail.md'
    @spt_cert.public.exam_files/locales/cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/results_pass.md'
    @spt_cert.public.exam_files/locales/cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/cn/welcomepage.md'
    @spt_cert.public.exam_files/locales/cn/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/en/examdata.yaml'
    @spt_cert.public.exam_files/locales/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/en/results_fail.md'
    @spt_cert.public.exam_files/locales/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/en/results_pass.md'
    @spt_cert.public.exam_files/locales/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/en/sampleexam.yaml'
    @spt_cert.public.exam_files/locales/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/en/welcomepage.md'
    @spt_cert.public.exam_files/locales/en/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/LC_MESSAGES/labels.mo'
    @spt_cert.public.exam_files/locales/es/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/LC_MESSAGES/labels.po'
    @spt_cert.public.exam_files/locales/es/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/examdata.yaml'
    @spt_cert.public.exam_files/locales/es/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/results_fail.md'
    @spt_cert.public.exam_files/locales/es/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/results_pass.md'
    @spt_cert.public.exam_files/locales/es/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/es/welcomepage.md'
    @spt_cert.public.exam_files/locales/es/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/LC_MESSAGES/labels.mo'
    @spt_cert.public.exam_files/locales/fr/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/LC_MESSAGES/labels.po'
    @spt_cert.public.exam_files/locales/fr/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/examdata.yaml'
    @spt_cert.public.exam_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/results_fail.md'
    @spt_cert.public.exam_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/results_pass.md'
    @spt_cert.public.exam_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/fr/welcomepage.md'
    @spt_cert.public.exam_files/locales/fr/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/LC_MESSAGES/labels.mo'
    @spt_cert.public.exam_files/locales/ja/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/LC_MESSAGES/labels.po'
    @spt_cert.public.exam_files/locales/ja/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/examdata.yaml'
    @spt_cert.public.exam_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/results_fail.md'
    @spt_cert.public.exam_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/results_pass.md'
    @spt_cert.public.exam_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ja/welcomepage.md'
    @spt_cert.public.exam_files/locales/ja/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/LC_MESSAGES/labels.mo'
    @spt_cert.public.exam_files/locales/ko/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/LC_MESSAGES/labels.po'
    @spt_cert.public.exam_files/locales/ko/LC_MESSAGES/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/examdata.yaml'
    @spt_cert.public.exam_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/results_fail.md'
    @spt_cert.public.exam_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/results_pass.md'
    @spt_cert.public.exam_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/locales/ko/welcomepage.md'
    @spt_cert.public.exam_files/locales/ko/ auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/pyproject.toml'
    @spt_cert.public.exam_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/snowflake.yml'
    @spt_cert.public.exam_files auto_compress=false overwrite=true;
PUT 'file:///{{ env.CI_PROJECT_DIR }}/dataops/event/exam_app/streamlit_app.py'
    @spt_cert.public.exam_files auto_compress=false overwrite=true;
alter stage spt_cert.public.exam_files refresh;
ALTER STAGE spt_cert.public.exam_files REFRESH;

CREATE OR REPLACE STREAMLIT spt_cert.public.spt_cert_exam
    FROM '@spt_cert.public.exam_files'
    MAIN_FILE = 'streamlit_app.py'
    QUERY_WAREHOUSE = SPT_EXAM_WH
    RUNTIME_NAME = 'SYSTEM$ST_CONTAINER_RUNTIME_PY3_11'
    COMPUTE_POOL = SPT_EXAM_POOL
    EXTERNAL_ACCESS_INTEGRATIONS = (pypi_access_integration);

ALTER STREAMLIT spt_cert.public.spt_cert_exam ADD LIVE VERSION FROM LAST;

GRANT USAGE ON STREAMLIT spt_cert.public.spt_cert_exam TO ROLE PUBLIC;
