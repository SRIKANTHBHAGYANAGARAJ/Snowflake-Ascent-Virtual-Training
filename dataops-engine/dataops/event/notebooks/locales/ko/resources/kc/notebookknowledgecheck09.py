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
        "prompt": "이전에 작동했던 SELECT 문을 실행했는데 이제 테이블이 존재하지 않는다는 오류 메시지가 표시되면 무엇을 확인해야 합니까?",
        "choices": [
            {"text": "컨텍스트 역할", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "클라우드 공급자", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "현재 리전", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "컨텍스트 웨어하우스", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "왼쪽 하단의 내 이름 아래에 있는 역할", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "다음 오브젝트 중 컴퓨팅 성능이 가장 큰 것은 무엇입니까?",
        "choices": [
            {"text": "Snowflake 웨어하우스", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "Snowflake 데이터베이스", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 스키마", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 시퀀스", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 데이터 마트", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "다음 오브젝트 중 스토리지 컨테이너 계층 구조에서 가장 낮은 것은 무엇입니까?",
        "choices": [
            {"text": "Snowflake Table", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "Snowflake 데이터베이스", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 스키마", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 리전", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 계정", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "아래 설명 중 Snowflake의 External Stage를 설명하는 것은 무엇입니까?",
        "choices": [
            {"text": "스테이지는 Snowflake와 클라우드 폴더 사이에 “창”을 제공할 수 있습니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "스테이지는 테이블의 새 로우마다 고유 ID를 생성하는 카운터로 사용할 수 있습니다. 시작 값과 증가분을 할당합니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "스테이지를 사용하면 데이터베이스 테이블을 그룹화할 수 있습니다. 이를 위해 GARDEN_PLANTS 데이터베이스에 세 개의 스테이지를 만들었습니다. 하나는 VEGGIES라는 이름이었습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q5": {
        "prompt": "다음 중 Snowflake Cortex LLM 또는 AI Function이 아닌 것은 무엇입니까?",
        "choices": [
            {"text": "AI_CONTENT", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "AI_TRANSLATE", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "SUMMARIZE", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "AI_PARSE_DOCUMENT", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "AI_COUNT_TOKENS", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "AI_COMPLETE", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q6": {
        "prompt": "Snowflake Cortex에서 COMPLETE() 또는 AI_COMPLETE() 함수의 주요 목적은 무엇입니까?",
        "choices": [
            {"text": "지정된 프롬프트를 기반으로 언어 모델에서 응답(완성)을 생성하는 것입니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "텍스트를 미리 정의된 카테고리로 분류하는 것입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "비정형 문서에서 정형 데이터를 추출하는 것입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "언어 간 텍스트를 자동으로 번역하는 것입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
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