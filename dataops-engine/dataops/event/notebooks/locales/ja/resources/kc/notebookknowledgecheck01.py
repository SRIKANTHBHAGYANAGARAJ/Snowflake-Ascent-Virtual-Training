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
        "prompt": "Snowflakeのインターフェイスについて、以下のうち正しい記述はどれですか。",
        "choices": [
            {"text": "MainおよびNotetakeという名前である", "is_correct": False, "feedback": "やり直す"},
            {"text": "Classic ConsoleおよびSnowdriftという名前である", "is_correct": False, "feedback": "やり直す"},
            {"text": "それぞれにオブジェクトブラウザーがある", "is_correct": True, "feedback": "そうですね！"},
            {"text": "オブジェクトピッカーがあるのはMainインターフェイスのみである", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "Snowflakeのインターフェイスについて、以下のうち正しい記述はどれですか。",
        "choices": [
            {"text": "SnowflakeノートブックのセルタイプにはSQLとPythonが含まれる", "is_correct": True, "feedback": "そうですね！"},
            {"text": "SnowflakeワークシートはSQLとJavaScriptの両方で提供されている", "is_correct": False, "feedback": "やり直す"},
            {"text": "SnowflakeノートブックのセルタイプにはScalaとJavaScriptが含まれる", "is_correct": False, "feedback": "やり直す"},
            {"text": "SnowflakeのPythonワークシートには、COBOLで関数をデプロイするオプションが含まれる", "is_correct": False, "feedback": "やり直す"},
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