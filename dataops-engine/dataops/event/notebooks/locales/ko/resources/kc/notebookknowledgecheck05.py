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
        "prompt": "Snowflake 웨어하우스에 대한 참인 설명은 무엇입니까?",
        "choices": [
            {"text": "Snowflake 웨어하우스는 쿼리 실행, 데이터 로드 및 기타 작업 수행을 위한 컴퓨팅 성능을 제공합니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "Snowflake 웨어하우스는 조직의 데이터 하위 섹션을 보관한다는 점에서 Data Mart와 같습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "기능적으로 Snowflake 웨어하우스는 노트북 CPU보다 스프레드시트 워크북에 더 가깝습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Snowflake 웨어하우스는 Kimball 및 Inmon 데이터 웨어하우징 이론에 기반한 구조로 데이터를 보관하도록 설계되었습니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "Scaling OUT/BACK과 Scaling UP/DOWN은 쉽게 혼동됩니다. Snowflake 웨어하우스 스케일링에 대한 참인 설명은 무엇입니까?",
        "choices": [
            {"text": "XS 웨어하우스를 변경하여 M으로 만드는 것은 Scaling UP의 예입니다", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "XS 웨어하우스를 변경하여 M으로 만드는 것은 Scaling OUT의 예입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "XS 웨어하우스가 증가한 워크로드를 처리하기 위해 클러스터를 자동으로 추가하는 것은 Scaling UP의 예입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "XS 웨어하우스가 증가한 워크로드를 처리하기 위해 클러스터를 자동으로 추가하는 것은 Scaling DOWN의 예입니다", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "웨어하우스는 수동으로 UP 또는 DOWN 스케일링할 수 있습니다. 자동으로 OUT 스케일링되도록 설정할 수 있습니다. Scaling OUT의 반대는 무엇입니까?",
        "choices": [
            {"text": "Scaling Back", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "De-Scaling", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Shedding Clusters", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "Scaling DOWN", "is_correct": False, "feedback": "다시 시도해 보세요."},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "기존 웨어하우스를 언제 Scale Up해야 합니까?",
        "choices": [
            {"text": "Scale Up의 영향, 즉 시간당 사용 크레딧 증가를 신중하게 고려한 경우", "is_correct": True, "feedback": "맞습니다!"},
            {"text": "심심해서 재미있어 보여 시도해 보고 싶을 때", "is_correct": False, "feedback": "다시 시도해 보세요."},
            {"text": "신중한 동료보다 자유분방한 동료가 더 큰 소리로 그렇게 하라고 외칠 때", "is_correct": False, "feedback": "다시 시도해 보세요."},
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