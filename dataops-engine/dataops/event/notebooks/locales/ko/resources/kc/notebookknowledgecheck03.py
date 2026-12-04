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
        "prompt": "노트북 셀 상태 표시기에 대한 다음 설명 중 올바른 것은 무엇입니까?",
        "choices": [
            {"text": "빨간색 - 오류가 발생했습니다.", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "파란색 점 - 셀이 수정되지 않았음을 나타냅니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "노란색 - 셀이 현재 실행 중입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "깜박이는 회색 - 셀이 일시 중지되어 사용자 입력을 기다리고 있습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "VEGGIES라는 스키마를 생성했지만 노트북 SQL 셀에서 SHOW SCHEMAS 명령을 실행해도 표시되지 않습니다. 현재 역할에 해당 스키마에 대한 액세스 권한이 있다고 가정할 때, 아래 옵션 중 어떤 것이 스키마를 결과에 표시되도록 합니까?",
        "choices": [
            {"text": "USE DATABASE 문으로 데이터베이스 컨텍스트를 SPT_GARDEN_PLANTS로 설정합니다(그런 다음 다시 실행).", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "기본 역할을 SYSADMIN으로 변경합니다(그런 다음 다시 실행).", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "웨어하우스 VEGGIES_WH가 재개되었는지 확인합니다(그런 다음 다시 실행).", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "show schemas 명령에 “all”을 추가합니다(그런 다음 다시 실행).", "is_correct": False, "feedback": "다시 시도해 보세요."},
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