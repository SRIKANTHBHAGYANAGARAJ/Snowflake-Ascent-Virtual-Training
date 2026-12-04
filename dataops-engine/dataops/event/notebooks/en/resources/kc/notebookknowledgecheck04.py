# Knowledge Check questions in Workspace Notebooks

# Usage:
#   1. Put this file into your Workspace
#   2. Edit the questions below. Add more as needed. Each needs a unique id (Ex "q1", "q2", etc.)
#   3. Create a Python Cell in your notebook with one of the below.
#       (Use the proper relative path to this file.)
#       
#       from resources.notebookknowlegecheck import display_all_questions
#       display_all_questions()
#
# 
#       from resources.notebookknowlegecheck import display_question
#       display_question("q1")
#       display_question("q2")



question_data = {

    "q1": {
        "prompt": "Snowflake made minor changes to the SQL as it created the table. What changes were made?",
        "choices": [
            {"text": "Snowflake converted the TEXT data type to VARCHAR", "is_correct": True, "feedback": "Correct!"},
            {"text": "Snowflake changed the name of the table", "is_correct": False, "feedback": "Try again"},
            {"text": "Snowflake converted the NUMBER data type to VARCHAR", "is_correct": False, "feedback": "Try again"},
            {"text": "Snowflake changed the owner to SYSADMIN", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "How can you PREVIEW data in a table while in an Notebook?",
        "choices": [
            {"text": "You can find the table in the Object Picker, click on the table name, then click on Data Preview", "is_correct": True, "feedback": "Correct!"},
            {"text": "You can set your notebook context TABLE dropdown menu to PREVIEW, which is designed for data previewing", "is_correct": False, "feedback": "Try again"},
            {"text": "You can set your notebook context ROLE dropdown menu to PUBLIC, which is designed for data previewing", "is_correct": False, "feedback": "Try again"},
            {"text": "You can right-click on the table name and choose the \"Table Preview Now\" option", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "What is the role of a LIMIT in a SELECT statement?",
        "choices": [
            {"text": "You can use it to quickly ask for a limited set of rows", "is_correct": True, "feedback": "Correct!"},
            {"text": "You can use it to quickly ask for a limited set of tables", "is_correct": False, "feedback": "Try again"},
            {"text": "You can use it to quickly ask for a limited set of columns", "is_correct": False, "feedback": "Try again"},
            {"text": "You can use it to quickly ask for a limited set of schemas", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "Which Role should own your ROOT_DEPTH table created earlier?",
        "choices": [
            {"text": "Your SPT_LEARNER_RL", "is_correct": True, "feedback": "Correct!"},
            {"text": "ACCOUNTADMIN", "is_correct": False, "feedback": "Try again"},
            {"text": "SYSADMIN", "is_correct": False, "feedback": "Try again"},
            {"text": "PUBLIC", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    }
}




#######

from IPython.display import display, HTML
from random import shuffle, randint

css_template = '''
<style>
.question {
    font-family: Arial, sans-serif;
    margin: 20px 0; 
    padding: 16px; 
    border: 1px solid #d0d0d0; 
    border-radius: 10px; 
    background: #fafafa;
}

.choice {
    position: relative;
    margin-bottom: 3px;
}
.choice-input {
    position: absolute;
    top: 10px;
}

.choice-text {
    display: block;
    padding: 10px;
    padding-left: 30px;
}

.choice-text:hover {
    background-color: #e8f0fe;
}

.choice-feedback {
    display: none;
    padding: 10px;
}

/* CORRECT_SELECTOR */ {
    .choice-input:checked ~ .choice-text {
        background-color: #e6f4ea; 
    }
    .choice-feedback {
        color: #1e7e34;
    }
    .choice-feedback::before {
        content: "✅ ";
    }
}

/* INCORRECT_SELECTOR */  { 
    .choice-input:checked ~ .choice-text {
        background-color: #fce8e6;
    }
    .choice-feedback {
        color: #c62828;
    }
    .choice-feedback::before {
        content: "❌ ";
    }
}

.choice-input:checked ~ .choice-text .choice-feedback {
    display: block;
}
</style>
'''

def display_question (question_id):
    if question_id not in question_data:
        return
        
    q = question_data[question_id]

    if q["shuffle_choices"]:
        shuffle(q["choices"])

    html = f'<div class="question"><h4 class="stem">{q["prompt"]}</h4>'

    correct_selectors = []
    incorrect_selectors = []
    for choice in q["choices"]:
        choice_id = f"{question_id}-{randint(0, 999999999999999999)}"
        input_type = "checkbox" if q["multiselect"] else "radio"
        if choice["is_correct"]:
            correct_selectors.append(f".choice.{choice_id}")
        else:
            incorrect_selectors.append(f".choice.{choice_id}")
        html += f'''
            <div class="choice {choice_id}">
                <input type="{input_type}" name="{question_id}" id="input-{choice_id}" class="choice-input" />
                <label class="choice-text" for="input-{choice_id}">{choice["text"]}<div class="choice-feedback">{choice["feedback"]}</div></label>
            </div>
        '''
    html += "</div>"

    if len(correct_selectors) == 0:
        correct_selectors.append(f".choice.null")
    if len(incorrect_selectors) == 0:
        incorrect_selectors.append(f".choice.null")
    css = css_template.replace("/* CORRECT_SELECTOR */", ", ".join(correct_selectors))
    css = css.replace("/* INCORRECT_SELECTOR */", ", ".join(incorrect_selectors))
    
    display(HTML(css + html))

def display_all_questions ():
    for question_id in question_data:
        display_question(question_id)