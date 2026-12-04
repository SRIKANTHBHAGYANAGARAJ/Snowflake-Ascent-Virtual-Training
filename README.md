# Snowflake Ascent Virtual Training 🚀

Welcome to my portfolio repository for the **Snowflake Ascent Virtual Training** program. This repository contains my completed hands-on lab notebooks and a detailed breakdown of the DataOps automation engine used to provision these environments.

## 🎓 Badge Earned
<a href="https://achieve.snowflake.com/8c978636-2ac0-4b3a-b566-17dbbc677a64#acc.R1CK4WsX" target="_blank">
  <img src="badge.jpg" alt="Snowflake Badge" width="250">
</a>

## 📚 Detailed Lab Breakdown
Click on any lab below to expand and read the details.

<details>
<summary><b>Lab 1: Interacting with Snowflake</b></summary>
<br>

**File:** `ob_lab_1_interacting_with_snowflake.ipynb`

**What I did:** I explored the Snowsight UI, specifically focusing on **Snowflake Notebooks**. I learned how to connect a notebook to a compute service, run SQL and Python cells, and use Jinja syntax (`{{variable}}`) to pass Python variables dynamically into SQL queries.

**Key Concept:** Understanding the unified development environment where data engineers and data scientists can collaborate using SQL and Python side-by-side.
</details>

<details>
<summary><b>Lab 3: Database Object Hierarchy</b></summary>
<br>

**File:** `ob_lab_3_database_object_hierarchy.ipynb`

**What I did:** I used the Snowsight Object Browser to create databases, drop default schemas, and create specific schemas (`VEGGIES`, `FRUITS`, `FLOWERS`). I also explored the `SNOWFLAKE_SAMPLE_DATA` database to understand how Snowflake organizes objects.

**Key Concept:** Mastered the Snowflake hierarchy: **Account > Database > Schema > Table/View**. I also learned how to query metadata using `SHOW` commands and how context (`USE ROLE`, `USE DATABASE`) dictates what data you can see.
</details>

<details>
<summary><b>Lab 4: Tables, Data Types & Loading Data</b></summary>
<br>

**File:** `ob_lab_4_tables_datatypes_loading_data.ipynb`

**What I did:** I created a table (`ROOT_DEPTH`) with specific data types (`NUMBER`, `TEXT`). I inserted data using `INSERT INTO` statements. I also learned advanced `SELECT *` variations: `EXCLUDE` (to hide columns), `REPLACE` (to modify column values on the fly), `RENAME` (to alias columns), and `ILIKE` (to filter columns by pattern).

**Key Concept:** Data Definition Language (DDL) and Data Manipulation Language (DML). Also learned how Snowflake automatically casts data types and the importance of ending statements with semicolons.
</details>

<details>
<summary><b>Lab 5: Virtual Warehouses and Context</b></summary>
<br>

**File:** `ob_lab_5_warehouses_and_context.ipynb`

**What I did:** I resized a Virtual Warehouse from X-Small to Small via the UI, and then used the `ALTER WAREHOUSE` command to scale it back down to X-Small to save costs. I explored the `Cost Management` dashboard to view credit consumption.

**Key Concept:** Snowflake separates **Compute (Warehouses)** from **Storage**. Understanding how to right-size a warehouse is critical to prevent "bill shock." I learned that XS warehouses use 1 credit/hour, while larger ones use exponentially more.
</details>

<details>
<summary><b>Lab 6: The Load Wizard and Snowflake Marketplace</b></summary>
<br>

**File:** `ob_lab_6_load_wizard_marketplace.ipynb`

**What I did:** I used the Snowsight UI "Load Data" wizard to ingest CSV files from local storage into the `VEGETABLE_DETAILS` table. I handled different file formats (comma-separated vs. pipe-separated) and cleaned up duplicate data using `DELETE` and `UPPER()` functions. I also explored the **Snowflake Marketplace** to access free, shared third-party data sets (like the Goodreads AI Training Dataset) without having to load or copy it.

**Key Concept:** Data Ingestion. I learned that Snowflake allows you to query shared data directly via **Data Exchange** (Zero-Copy Sharing). I also learned how to clone tables instantly using `CLONE` (Zero-Copy Cloning), which creates a metadata snapshot without duplicating the physical storage.
</details>

<details>
<summary><b>Lab 7: Check Your Code</b></summary>
<br>

**File:** `ob_lab_7_check_your_code.ipynb`

**What I did:** I used `INFORMATION_SCHEMA` (metadata tables) to verify that my tables and schemas were created correctly. I queried `QUERY_HISTORY_BY_USER` to find previous `DELETE` operations. Finally, I used **Time Travel** to query a historical version of the `VEGETABLE_DETAILS` table *before* a specific `DELETE` statement was run.

**Key Concept:** Data Governance and Auditing. Time Travel allows you to recover accidentally deleted data or dropped tables within a retention period (e.g., 7 days) without needing a backup restore.
</details>

<details>
<summary><b>Lab 8: Stages and Semi-Structured Data</b></summary>
<br>

**File:** `ob_lab_8_stages_and_semi_structured_data.ipynb`

**What I did:** I created an **External Stage** pointing to an Amazon S3 bucket (`s3://uni-lab-files`). I used the `COPY INTO` command to load pipe-delimited and TSV files into tables. I then worked with **Semi-Structured Data** by loading a JSON file into a `VARIANT` column and querying it using dot notation (e.g., `record:PLANT_NAME::STRING`).

**Key Concept:** Snowflake's ability to natively ingest JSON, Avro, ORC, and Parquet. The `VARIANT` data type allows you to store nested data without a predefined schema, making it perfect for semi-structured data.
</details>

<details>
<summary><b>Lab 9: Unstructured Data and Cortex LLM Functions</b></summary>
<br>

**File:** `ob_lab_9_unstructured_data_cortex_llm_functions.ipynb`

**What I did:** I used a **Directory Table** to list 129 PDF files in a stage. I then used the **Snowflake Cortex AI** functions to process these unstructured documents:
- `AI_PARSE_DOCUMENT`: Extracted text from the PDFs using OCR.
- `AI_CLASSIFY`: Automatically categorized the extracted text (e.g., classifying plant names) using a list of predefined categories.
- `AI_TRANSLATE`: Translated text from English to Spanish and back.
- `AI_COMPLETE`: Passed an aggregated text prompt to the `mistral-7b` LLM to ask questions like "Which plant would take the shortest amount of time to cook?" based on the parsed data.

**Key Concept:** **Snowflake Cortex** brings Generative AI directly to the data. You don't need to move your data to an external LLM; you can call LLM functions natively via SQL, ensuring data security and governance.
</details>

---

## 🛠️ Bonus: DataOps Hands-on Lab (HOL) Engine
During this program, I also explored the underlying **Snowflake DataOps HOL Engine** that powers these lab environments. This infrastructure automates the provisioning of child attendee accounts for events. 

*📁 You can view the full DataOps engine code and configuration in the [dataops-engine](./dataops-engine) folder of this repository.*

**Key components I learned:**
*   **CI/CD Pipeline Automation:** Utilizing GitLab CI/CD variables and Jinja SQL templates to dynamically configure attendee accounts.
*   **Automated Deployments:** Using the `PUT` command and `CREATE NOTEBOOK` / `CREATE STREAMLIT` SQL scripts to automatically deploy hands-on labs and apps directly into attendee Snowflake accounts.
*   **Data Sharing:** Leveraging Internal Marketplace Listings and mounting them to child accounts to provide secure, zero-copy data access to attendees.
*   **Dynamic Documentation:** Generating custom event documentation using MkDocs and Markdown.

---
*Created by Srikanth Bhagyanagaraj*
