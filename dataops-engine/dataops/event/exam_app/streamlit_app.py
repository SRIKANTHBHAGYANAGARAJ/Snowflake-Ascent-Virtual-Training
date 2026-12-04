# Import python packages
import streamlit as st
from snowflake.snowpark.context import get_active_session
from snowflake.snowpark.functions import col, lit, when_matched, when_not_matched, try_parse_json, call_udf
import os
import re
import yaml
import random
import gettext
from datetime import datetime


## CONFIG
DBNAME = "SPT_CERT"
EXAMDATA_FILE = "examdata.yaml"
SHOW_ALL_ITEMS = False   # Set to True for testing. Will show all questions
LOCALE = "en"
LOCALE_OPTIONS = ["en", "ko", "ja", "cn", "es", "fr"]

def show_welcome_page ():
    global start_time
    global dora_greeting_sent
    
    with main_content.container():
        st.selectbox("Language", LOCALE_OPTIONS, key="locale", format_func=format_language_selectbox)
        
        with open(f"locales/{LOCALE}/welcomepage.md", "r", encoding="utf-8") as file:
            st.markdown(file.read())

        # Collect user information, if needed
        if dora_greeting_sent == False:
            render_userinfoinput_startbutton()
        else:
            # Just start button
            with st.container(horizontal_alignment="center"):
                start_button = st.button(_("Start Assessment"), type="primary", key="startexambutton")
                # Button handled in Main code
    
            
@st.fragment()
def render_userinfoinput_startbutton ():
    global dora_greeting_sent
    
    with st.container(border=True):
        user_firstname = st.text_input(_("First Name"), key="user_firstname");
        user_middlename = st.text_input(_("Middle Name"), key="user_middlename");
        user_lastname = st.text_input(_("Last Name"), key="user_lastname");
        user_email = st.text_input(_("Email"), key="user_email");
        user_emailconfirm = st.text_input(_("Confirm Email"), key="user_emailconfirm");
        
    with st.container(horizontal_alignment="center"):
        start_button = st.button(_("Start Assessment"), type="primary")
        
    if (start_button):
        # validate user info
        fn = user_firstname.strip()
        mn = user_middlename.strip()
        ln = user_lastname.strip()
        em = user_email.strip()
        emc = user_emailconfirm.strip()
        if fn == "" or ln == "" or em == "" or emc == "":
            st.error(_("Please provide your name and email."))
        elif re.search(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$", em) == None:
            st.error(_("Please provide a valid email address."))
        elif em != emc:
            st.error(_("Email addresses do not match. Check your email address carefully."))
        else:
            with st.spinner(_("Starting exam...")):
                # send greeting and log in DB
                session = get_active_session()
                tmp_df = session.create_dataframe([[]])
                tmp_df.select(call_udf("SPT_CERT.DATA.GREETING", lit(em), lit(fn), lit(mn), lit(ln))).collect()
                
                session.sql(f"INSERT INTO {DBNAME}.DATA.EVENTS (EVENT_CODE) VALUES ('DORA_GREETING_SENT')").collect()
                dora_greeting_sent = True
            
            st.session_state["startexam"] = True
            st.rerun()


def show_exam_page ():
    global selected_items
    global time_limit_minutes
    global start_time
    load_exam_items()

    with main_content.container():
        ## Render page
        
        # Generate exam items
        for item in selected_items:
            render_exam_item(item)
    
        render_confirm_submit_button()

    # Set up time limit, if any
    if time_limit_minutes != None:
        with st.bottom:
            create_timelimit()
        
                    


def show_results_page (attempt_info):
    global attempt_number
    global max_attempts
    with main_content.container():
        st.selectbox("Language", LOCALE_OPTIONS, key="locale", format_func=format_language_selectbox)

        # Show Dora failure and retry
        if attempt_info["DORA_REPORTED"] == False and attempt_info["PASSED"]:
            st.error(_("There was an error reporting your test results."))
            if st.button(_("Retry")):
                dora_success = report_to_dora(True)
                if dora_success:
                    update_attempts_table(
                        attempt_info["ATTEMPT_NUMBER"],
                        attempt_info["START_TIMESTAMP"],
                        attempt_info["END_TIMESTAMP"],
                        attempt_info["SCORE"],
                        attempt_info["PASSED"],
                        True
                    )

        score_formatted = f'{attempt_info["SCORE"]:.0%}'
        if (attempt_info["PASSED"]):
            with open(f"locales/{LOCALE}/results_pass.md", "r", encoding="utf-8") as file:
                st.markdown(file.read().replace("{{score_formatted}}", score_formatted))
            st.snow()
        else:
            with open(f"locales/{LOCALE}/results_fail.md", "r", encoding="utf-8") as file:
                st.markdown(file.read().replace("{{score_formatted}}", score_formatted))
            st.markdown("---")

            #Retry 
            if attempt_number <= max_attempts:
                r = max_attempts - attempt_number + 1
                st.markdown(_("You may attempt this exam {r} more time(s).").format(r=r))
                with st.container(horizontal_alignment="center"):
                    retry_button = st.button(_("Retry"), type="primary", key="retrybutton")
                    # This button is handled in main code
                #if retry_button:
                    #retry_exam()
            else:
                st.markdown(_(f"You are no longer allowed to attempt this exam."))
                


@st.fragment()
def create_timelimit():
    HTML = '<div id="countdown-timer"></div>'
    CSS = '''
    #countdown-timer {
        background-color: #dfdfdf;
        padding: 5px;
    }
    #countdown-timer.lastminute {
        background-color: #ffc0c0;
    }
    '''
    JS = '''
    export default function(component) {
        const { data, setTriggerValue, parentElement } = component;
        const startTime = Date.now();
        window.clearTimeout(window.SF_EXAM_TIMER_ID);
        oneSecondMore();

        function oneSecondMore () {
            window.SF_EXAM_TIMER_ID = window.setTimeout(() => {
                const minLeft = data.timeLimit - ((Date.now() - startTime) / 60000);
                const displayElem = parentElement.querySelector("#countdown-timer");
                if (minLeft > 1) {
                    const m = Math.ceil(minLeft);
                    displayElem.innerHTML = `⏱️ ${m} m`;
                } else {
                    displayElem.classList.add("lastminute");
                    const s = Math.ceil(minLeft * 60);
                    displayElem.innerHTML = `⏱️ ${s} s`;
                }
    
                if (minLeft <= 0) {
                    setTriggerValue("clicked", true);
                } else {
                    oneSecondMore();
                }
            }, 1000);
        }
    }
    ''';

    timer = st.components.v2.component(
        "timer",
        html=HTML,
        css=CSS,
        js=JS
    )
    data = {"timeLimit": time_limit_minutes}
    result = timer(data=data, on_clicked_change=lambda: None)
    if result.clicked:
        with main_content.container():
            st.markdown("# Time's up!")
            st.spinner(text=_("Submitting exam..."))
        submit_answers(True)
        st.rerun()

def retry_exam ():
    global attempt_number
    attempt_number += 1
    show_welcome_page()

def start_exam ():
    if attempt_number <= max_attempts:
        global start_time
        start_time = datetime.now()
        show_exam_page()
        update_attempts_table(attempt_number, start_time, None, None, None, False)

def update_attempts_table (attemptnum, starttime, endtime, score, passed, dora_reported):
    session = get_active_session()
    attempt_df = session.create_dataframe(
        [[attemptnum, starttime, endtime, score, passed, dora_reported]],
        schema=["ATTEMPT_NUMBER", "START_TIMESTAMP", "END_TIMESTAMP", "SCORE", "PASSED", "DORA_REPORTED"]
    )
    attempts_table = session.table(f"{DBNAME}.DATA.ATTEMPT_INFO")
    attempts_table.merge(
        source= attempt_df,
        join_expr= (attempts_table.col("ATTEMPT_NUMBER") == attempt_df.col("ATTEMPT_NUMBER")),
        clauses=[
            when_matched().update(
                {
                    "ATTEMPT_NUMBER": attemptnum,
                    "START_TIMESTAMP": starttime, 
                    "END_TIMESTAMP": endtime,
                    "SCORE": score,
                    "PASSED": passed,
                    "DORA_REPORTED": dora_reported
                }
            ),
            when_not_matched().insert(
                {
                    "ATTEMPT_NUMBER": attemptnum,
                    "START_TIMESTAMP": starttime, 
                    "END_TIMESTAMP": endtime,
                    "SCORE": score,
                    "PASSED": passed,
                    "DORA_REPORTED": dora_reported
                }
            )
        ]
    )
    
def load_exam_metadata ():
    global passing_score
    global time_limit_minutes
    global max_attempts
    
    # Parse the exam data
    with open(f"locales/{LOCALE}/{EXAMDATA_FILE}", "r", encoding="utf-8") as file:
        try:
            exam_data = yaml.safe_load(file)
        except yaml.YAMLError as error:
            st.error(f"Error parsing YAML file: {error}")
            return

    passing_score = exam_data["exam"]["passingPercent"]
    if "timeLimitMinutes" in exam_data["exam"]:
        time_limit_minutes = exam_data["exam"]["timeLimitMinutes"]
    if "maxAttempts" in exam_data["exam"]:
        max_attempts = exam_data["exam"]["maxAttempts"]

def load_exam_items ():
    global selected_items
    global passing_score
    global time_limit_minutes
    global max_attempts
    
    # Parse the exam data
    with open(f"locales/{LOCALE}/{EXAMDATA_FILE}", "r", encoding="utf-8") as file:
        try:
            exam_data = yaml.safe_load(file)
        except yaml.YAMLError as error:
            st.error(f"Error parsing YAML file: {error}")
            return
    
    # Select items from each question bank, as specified in YAML file
    selected_items = []
    for qb in exam_data["exam"]["questionBanks"]:
        items = qb["items"]
        shuffled_items = random.sample(items, len(items))
        select_count = len(shuffled_items) if SHOW_ALL_ITEMS else qb["randomSelectCount"]
        for a in range(select_count):
            selected_items.append(shuffled_items[a])
    
    # shuffle all items - currently each question bank is in order
    random.shuffle(selected_items)

    # shuffle all answer choices
    for item in selected_items:
        dict_items = list(item["choices"].items())
        random.shuffle(dict_items)
        item["choices"] = dict(dict_items)



@st.fragment
def render_exam_item (item):
    with st.container(border=True):
        st.markdown(item["prompt"])
        
        if (item["multiselect"]):
            # Generate multiselect item
            for choice_id, text in item["choices"].items():
                key = f'item-{item["id"]}__{choice_id}'
                st.checkbox(text, key=key)
        else:
            # Generate single select item
            options = []
            choices = item["choices"]
            for choice_id in choices:
                options.append(choice_id)
            key = f'item-{item["id"]}'
            st.radio("", 
                     options, key=key, index=None, label_visibility="collapsed",
                     format_func= lambda x: choices[x]
            )

@st.fragment
def render_confirm_submit_button():
    with st.container(horizontal_alignment="center"):
        submit_button = st.button(_("Submit"), type="primary")
        
    if submit_button:
        confirm_submission()

@st.dialog(" ")
def confirm_submission():
    st.markdown(_("Are you sure you want to submit your answers. You cannot undo this action."))
    if st.button(_("Submit all answers"), type="primary"):
        with st.spinner(text=_("Submitting exam...")):
            submit_success = submit_answers()
            if submit_success:
                st.rerun()  # Close dialog. Then will re-route to results page

def submit_answers (force_submit=False):
    global selected_items
    global attempt_number
    global start_time
    global passing_score

    session = get_active_session()

    # Get responses and score them
    new_response_rows = []
    correct_count = 0
    incomplete_count = 0
    for item in selected_items:
        # Get response for each item
        item_id = item["id"]
        response = ""
        if item["multiselect"]:
            # Multi select item
            # create space separated string of selected choice ids
            responses = []
            for choice_id in item["choices"]:
                key = f'item-{item_id}__{choice_id}'
                is_selected = st.session_state[key]
                if is_selected:
                    responses.append(choice_id)
            responses.sort()
            response = str.join(" ", responses) if len(responses) > 0 else None
        else:
            # Single select item
            key = f'item-{item_id}'
            response = st.session_state[key]

        if response == None:
            incomplete_count += 1
            
        #Add response as a new row to be inserted
        new_response_rows.append([attempt_number, item_id, response])
        
        #Check score
        if response == item["answer"]:
            correct_count += 1

    # Do not proceed if there are unanswered questions
    if incomplete_count > 0 and force_submit == False:
        st.error(_("You have not answered {incomplete_count} question(s). Be sure to provide an answer to all questions, then try again.").format(incomplete_count=incomplete_count))
        return False
    
    # Update tables
    # remove any responses from DB of this attempt (should be none, but just in case)
    session.sql(f"DELETE FROM {DBNAME}.DATA.RESPONSES WHERE ATTEMPT_NUMBER = '{attempt_number}'").collect()

    # Add new responses
    insert_df = session.create_dataframe(new_response_rows, schema=["ATTEMPT_NUMBER", "ITEM_ID", "RESPONSE"])
    insert_df.write.insert_into(f"{DBNAME}.DATA.RESPONSES")

    # Calculate score and passed
    score = correct_count / len(selected_items)
    passed = score >= passing_score

    # Report to DORA
    dora_reported = report_to_dora(passed)
        
    # update the ATTEMPT_INFO table
    end_time = datetime.now()
    update_attempts_table(attempt_number, start_time, end_time, score, passed, dora_reported)

    
    return True

# Returns True if successfully reported
def report_to_dora (passed):
    session = get_active_session()
    if passed:
        dora_result = session.sql("select SPT_CERT.DATA.grader('ACC-SPT',TRUE,1,1,'Passed') as res, res[0]:description::string as D").collect()
        if dora_result[0]["D"] == "Passed":
            return True
    else:
        dora_result = session.sql("select SPT_CERT.DATA.grader('ACC-SPT',FALSE,0,1,'Failed') as res, res[0]:description::string as D").collect()
        if dora_result[0]["D"] == "Failed":
            return True
    return False


def format_language_selectbox (code):
    if code == "es":
        return "Español"
    if code == "fr":
        return "Français"
    if code == "ko":
        return "한국어"
    if code == "ja":
        return "日本語"
    if code == "cn":
        return "中文（简体）"
    return "English"
    
# Function to set up translation
def set_language(language):
    locale_dir = 'locales'
    translation = gettext.translation('labels', localedir=locale_dir, languages=[language], fallback=True)
    translation.install()
    return translation.gettext

#### Main

#Globals
selected_items = []
attempt_number = 1
passing_score = 0.8
main_content = st.empty()
start_time = None
time_limit_minutes = None
max_attempts = float('inf')
dora_greeting_sent = False


# Load Locale
if "locale" in st.session_state:
    LOCALE = st.session_state["locale"]
_ = set_language(LOCALE)

load_exam_metadata()

# Find if any previous attempt
session = get_active_session()
recent_attempts = session.sql(f'SELECT * FROM {DBNAME}.DATA.ATTEMPT_INFO ORDER BY ATTEMPT_NUMBER DESC LIMIT 2').collect()

# find attempt number
count_attempts = session.sql(f'SELECT COUNT(1) FROM {DBNAME}.DATA.ATTEMPT_INFO WHERE END_TIMESTAMP IS NOT NULL').collect()
attempt_number = count_attempts[0][0] + 1

# Check if DORA greeting already sent
greeting_count = session.sql(f"SELECT COUNT(1) FROM {DBNAME}.DATA.EVENTS WHERE EVENT_CODE = 'DORA_GREETING_SENT'").collect()
dora_greeting_sent = True if greeting_count[0][0] > 0 else False

# Route to correct page
startexambutton_pushed = st.session_state["startexambutton"] if "startexambutton" in st.session_state else False
startexamaction = st.session_state["startexam"] if "startexam" in st.session_state else False
retrybutton_pushed = st.session_state["retrybutton"] if "retrybutton" in st.session_state else False
if startexambutton_pushed or startexamaction:
    st.session_state["startexam"] = False
    start_exam()
elif retrybutton_pushed:
    show_welcome_page()
elif len(recent_attempts) == 0:
    # No recent attempts. Show welcome screen
    show_welcome_page()
elif recent_attempts[0]["END_TIMESTAMP"] == None:
    show_welcome_page()
else:
    # Most recent attempt was completed. Show results
    show_results_page(recent_attempts[0])
    # If this attempt was pass and Dora report failed, try reporting again
    if recent_attempts[0]["PASSED"] == True and recent_attempts[0]["DORA_REPORTED"] == False:
        with st.spinner():
            success = report_to_dora(True)
            if success == True:
                update_attempts_table(
                    recent_attempts[0]["ATTEMPT_NUMBER"],
                    recent_attempts[0]["START_TIMESTAMP"],
                    recent_attempts[0]["END_TIMESTAMP"],
                    recent_attempts[0]["SCORE"],
                    True, True
                )










