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
        "prompt": "If you run a SELECT statement that has worked in the past, but now you get an error message saying the table doesn't exist, what should you check?",
        "choices": [
            {"text": "Your context role", "is_correct": True, "feedback": "Correct!"},
            {"text": "Your cloud provider", "is_correct": False, "feedback": "Try again"},
            {"text": "Your current region", "is_correct": False, "feedback": "Try again"},
            {"text": "Your context warehouse", "is_correct": False, "feedback": "Try again"},
            {"text": "The role under your name in the lower left corner", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "Which of these objects has the most compute power?",
        "choices": [
            {"text": "A Snowflake Warehouse", "is_correct": True, "feedback": "Correct!"},
            {"text": "A Snowflake Database", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Schema", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Sequence", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Data Mart", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "Which of these objects is the lowest in the storage container hierarchy?",
        "choices": [
            {"text": "A Snowflake Table", "is_correct": True, "feedback": "Correct!"},
            {"text": "A Snowflake Database", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Schema", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Region", "is_correct": False, "feedback": "Try again"},
            {"text": "A Snowflake Account", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "Which of the statements below describes an external Stage in Snowflake?",
        "choices": [
            {"text": "A stage can provide a \"window\" between Snowflake and a cloud folder", "is_correct": True, "feedback": "Correct!"},
            {"text": "A stage can be used as a counter to generate unique ids for each new row in a table. We assign a starting value and an increment", "is_correct": False, "feedback": "Try again"},
            {"text": "A stage allows us to group database tables. For this, we created three stages in the GARDEN_PLANTS database. One was named VEGGIES", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q5": {
        "prompt": "Which of the following is not a Snowflake Cortex LLM or AI function?",
        "choices": [
            {"text": "AI_CONTENT", "is_correct": True, "feedback": "Correct!"},
            {"text": "AI_TRANSLATE", "is_correct": False, "feedback": "Try again"},
            {"text": "SUMMARIZE", "is_correct": False, "feedback": "Try again"},
            {"text": "AI_PARSE_DOCUMENT", "is_correct": False, "feedback": "Try again"},
            {"text": "AI_COUNT_TOKENS", "is_correct": False, "feedback": "Try again"},
            {"text": "AI_COMPLETE", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q6": {
        "prompt": "What is the main purpose of the COMPLETE() or AI_COMPLETE() functions in Snowflake Cortex?",
        "choices": [
            {"text": "To generate a response (completion) from a language model based on a given prompt", "is_correct": True, "feedback": "Correct!"},
            {"text": "To classify text into predefined categories", "is_correct": False, "feedback": "Try again"},
            {"text": "To extract structured data from unstructured documents", "is_correct": False, "feedback": "Try again"},
            {"text": "To translate text between languages automatically", "is_correct": False, "feedback": "Try again"}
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