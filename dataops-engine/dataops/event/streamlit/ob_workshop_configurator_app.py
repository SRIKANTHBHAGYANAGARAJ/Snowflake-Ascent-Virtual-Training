# This Streamlit app should be available to all users in the onboarding account
# perhaps even give USAGE on it to the role PUBLIC

# Import python packages
import streamlit as st
import os, locale
import gettext
import json

from snowflake.snowpark.files import SnowflakeFile
from snowflake.snowpark.context import get_active_session
from snowflake.core import Root, CreateMode

from PIL import Image

DEFAULT_LANGUAGE = "English"

session = get_active_session()
root = Root(session)

# Function to set up translation
def set_language(language):
    locale_dir = 'locales'
    translation = gettext.translation('labels', localedir=locale_dir, languages=[language], fallback=True)
    translation.install()
    return translation.gettext



# Function to validate the email format
def is_valid_email(email):
    import re
    pattern = r"^[\w\.-]+@[\w\.-]+\.\w+$"
    return re.match(pattern, email)

# Function to perform the config routine
def do_configuration(animal, language_option_path):
    
    session.sql(f"CALL {animal}_resources_db.notebooks.create_notebook_ln('{language_option_path}');").collect()
    label = _("Configuration complete for {animal}.")
    return label.format(animal=animal)

def on_language_selection_changed():
    st.session_state.language_option = st.session_state.m_language

# set page display
st.set_page_config(layout="centered")


# Initialize session state variables
if 'languages' not in st.session_state:
    with open('configuration.json','r') as stream:
        st.session_state.languages = json.load(stream)
        st.session_state.languages = { k: v for k,v in st.session_state.languages.items() if "enabled" in v and v["enabled"]==True }

languages = st.session_state.languages
language_list = list(languages.keys())

index = 0

if 'language_option' not in st.session_state:
    st.session_state.language_option = DEFAULT_LANGUAGE  
else:
    index = language_list.index(st.session_state.language_option)

_ = set_language(languages[st.session_state.language_option]['code'])



# Write directly to the app
st.title(_("Workshop Configurator :robot_face:"))

st.selectbox(_("Choose your language :globe_with_meridians:"), options=language_list, index=index, key="m_language", on_change=on_language_selection_changed)

# Define the form
with st.form(key='animal_form'):
    # requires this GRANT READ SESSION ON ACCOUNT TO ROLE streamlit_owner_role;
    sql = "SELECT CURRENT_USER();"
    df = session.sql(sql).collect()

    if df:
        animal = df[0][0] if (df[0][0]!=None) else ""   # Access the first row and first column value
        st.text_input(_('Your assigned learner name is:'), animal, disabled=True)
    else:
        animal = None
        st.write(_(":x: Unable to detect assigned user learner name."))

    
    # Submit button
    submit_button = st.form_submit_button(label=_('Submit'))
    
    # Validation and form submission handling
    if submit_button:        
        
        if not animal:
            st.error(_('The system has not been able to detect your assigned user learner name.'))
        else:
            try:
                # Show a spinner while the long process runs
                with st.spinner(_("Generating notebooks...Please wait.")):
                    result = do_configuration(animal, languages[st.session_state.language_option]['path'])
                st.write(_('Thank you! {result}').format(result=result))
                # if this completes successfully
                image = Image.open('ob_role_selection.png')                
                image2 = Image.open('ob_workspace_nav_1.png') 
                image3 = Image.open('ob_workspace_nav_2.png')
                image4 = Image.open('ob_workspace_nav_3.png')
                message = _('1. Ensure your role {animal}_LEARNER_RL is selected in the web UI (bottom left).').format(animal=animal)
                st.success(message)
                st.image(image)
                st.success(_('2. Navigate to Projects > Workspaces in the main menu.'))
                st.image(image2)
                st.success(_('3. From the Workspaces drop down menu, select {animal}_LABS.').format(animal=animal))                            
                st.image(image3)
                st.success(_('4. Open **LAB 1** notebook by clicking its name to get started!'))
                st.image(image4)
            
            except Exception as e:
                # This block will catch any other exceptions that were not specifically handled
                st.write(_("An unexpected error occurred: {e}").format(e=e))
