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
        "prompt": "Snowflake 스테이지 오브젝트의 이름을 LIKE_A_WINDOW_INTO_AN_S3_BUCKET으로 지정한 이유는 무엇이라고 생각합니까?",
        "choices": [
            {"text": "짧아서 입력하기 쉽기 때문입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "스테이지는 창문처럼 때때로 쉽게 깨질 수 있기 때문입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "“stage”는 위치처럼 들리며, 이 경우 위치는 우리가 만든 Snowflake 오브젝트가 아니라 S3 버킷이기 때문입니다", "is_correct": True, "feedback": "맞습니다!"},
        ],
        "multiselect": False,
        "shuffle_choices": False
    },

    "q2": {
        "prompt": "UPPER CASE, lower case, miXEd CaSe? 누가 신경 쓰나요? Snowflake의 대/소문자 구분에 대해 아래 설명 중 참인 것은 무엇입니까?",
        "choices": [
            {"text": "Snowflake는 큰따옴표로 묶지 않는 한 사용자가 항상 UPPER_CASE로 입력하려 했다고 가정합니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "HAPPY라는 테이블을 생성하면 Snowflake는 실제로 이름을 happy로 지정합니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "“hAppY”라는 테이블을 생성하면 이를 쿼리할 때마다 작은따옴표로 묶어야 합니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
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