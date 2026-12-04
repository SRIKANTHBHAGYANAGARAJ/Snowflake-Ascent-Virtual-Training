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
        "prompt": "What is a true statement about Snowflake Warehouses?",
        "choices": [
            {"text": "Snowflake Warehouses provide computing power to run queries, load data, and carry out other tasks", "is_correct": True, "feedback": "Correct!"},
            {"text": "Snowflake Warehouses are like Data Marts in that they hold subsections of data for an organization", "is_correct": False, "feedback": "Try again"},
            {"text": "Functionally, a Snowflake Warehouse is more like a spreadsheet workbook than a laptop CPU", "is_correct": False, "feedback": "Try again"},
            {"text": "Snowflake Warehouses were designed to hold data in structures based on Kimball and Inmon data warehousing theories", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "Scaling OUT/BACK and scaling UP/DOWN are easily confused. What is a true statement about scaling Snowflake Warehouses?",
        "choices": [
            {"text": "Altering an XS Warehouse and making it an M is an example of scaling UP", "is_correct": True, "feedback": "Correct!"},
            {"text": "Altering an XS Warehouse and making it an M is an example of scaling OUT", "is_correct": False, "feedback": "Try again"},
            {"text": "When an XS Warehouse automatically adds clusters to handle an increased workload, this is an example of scaling UP", "is_correct": False, "feedback": "Try again"},
            {"text": "When an XS Warehouse automatically adds clusters to handle an increased workload, this is an example of scaling DOWN", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "Warehouses can be manually scaled UP or DOWN. They can be set up so that they automatically scale OUT. What is the opposite of SCALING OUT?",
        "choices": [
            {"text": "Scaling Back", "is_correct": True, "feedback": "Correct!"},
            {"text": "De-Scaling", "is_correct": False, "feedback": "Try again"},
            {"text": "Shedding Clusters", "is_correct": False, "feedback": "Try again"},
            {"text": "Scaling DOWN", "is_correct": False, "feedback": "Try again"}
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "When should you scale up an existing warehouse?",
        "choices": [
            {"text": "When you have carefully considered the impact of scaling up: increased credits used per hour", "is_correct": True, "feedback": "Correct!"},
            {"text": "When you are bored and it seems like something fun to try", "is_correct": False, "feedback": "Try again"},
            {"text": "When a free-wheeling colleague is shouting louder at you to do so than a more conservative colleague", "is_correct": False, "feedback": "Try again"}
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