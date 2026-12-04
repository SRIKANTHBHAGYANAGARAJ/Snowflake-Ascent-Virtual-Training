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
        "prompt": "메타데이터의 정의는 무엇입니까?",
        "choices": [
            {"text": "데이터에 대한 데이터", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "메타에 대한 데이터", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "다른 데이터 위에 있는 데이터", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "Snowflake는 메타데이터의 일부를 어디에 저장합니까?",
        "choices": [
            {"text": "각 데이터베이스의 INFORMATION_SCHEMA 스키마", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "각 계정의 INFORMATION_DB 데이터베이스", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "각 데이터베이스의 METADATA_SCHEMA", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "각 데이터베이스의 INFO_METADATA 스키마", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "생성한 스키마를 확인하려면 그냥 눈으로 확인하면 되지 않을까요? 왜 그렇지 않습니까?",
        "choices": [
            {"text": "철자를 잘못 입력한 경우 눈으로는 이름 문제를 알아차리지 못할 수 있지만, 코드로 확인하면 이를 잡아낼 수 있기 때문입니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "어떤 이유로 확인을 자동화하고 싶을 수 있기 때문입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "수동 확인이 코딩보다 훨씬 더 재미있기 때문입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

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