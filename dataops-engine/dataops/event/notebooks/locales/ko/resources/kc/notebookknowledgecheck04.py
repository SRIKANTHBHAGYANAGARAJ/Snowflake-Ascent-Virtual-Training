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
        "prompt": "Snowflake는 테이블을 생성하면서 SQL을 약간 변경했습니다. 어떤 변경이 이루어졌습니까?",
        "choices": [
            {"text": "Snowflake가 TEXT 데이터 유형을 VARCHAR로 변환했습니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "Snowflake가 테이블 이름을 변경했습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake가 NUMBER 데이터 유형을 VARCHAR로 변환했습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake가 소유자를 SYSADMIN으로 변경했습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "노트북에서 테이블의 데이터를 어떻게 미리 볼 수 있습니까?",
        "choices": [
            {"text": "오브젝트 선택기에서 테이블을 찾고 테이블 이름을 클릭한 다음 Data preview를 클릭할 수 있습니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "노트북 컨텍스트 TABLE 드롭다운 메뉴를 데이터 미리보기용으로 설계된 PREVIEW로 설정할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "노트북 컨텍스트 ROLE 드롭다운 메뉴를 데이터 미리보기용으로 설계된 PUBLIC으로 설정할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "테이블 이름을 마우스 오른쪽 버튼으로 클릭하고 “Table Preview Now” 옵션을 선택할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "SELECT 문에서 LIMIT의 역할은 무엇입니까?",
        "choices": [
            {"text": "제한된 로우 집합을 빠르게 요청하는 데 사용할 수 있습니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "제한된 테이블 집합을 빠르게 요청하는 데 사용할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "제한된 컬럼 집합을 빠르게 요청하는 데 사용할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "제한된 스키마 집합을 빠르게 요청하는 데 사용할 수 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "앞서 생성한 ROOT_DEPTH 테이블은 어떤 역할이 소유해야 합니까?",
        "choices": [
            {"text": "나의 SPT_LEARNER_RL", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "ACCOUNTADMIN", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "SYSADMIN", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "PUBLIC", "is_correct": False, "feedback": "다시 시도해 보세요."},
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