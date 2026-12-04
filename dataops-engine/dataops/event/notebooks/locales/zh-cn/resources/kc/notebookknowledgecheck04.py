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
        "prompt": "Snowflake 在创建表时对 SQL 做了一项小调整。具体是哪项调整？",
        "choices": [
            {"text": "Snowflake 将 TEXT 数据类型转换为 VARCHAR", "is_correct": True, "feedback": "正确！"},
            {"text": "Snowflake 更改了表名", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 将 NUMBER 数据类型转换为 VARCHAR", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 将所有者更改为 SYSADMIN", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "在笔记本中，如何预览表中的数据？",
        "choices": [
            {"text": "可以在对象选择器中找到该表，点击表名，然后点击 Data Preview", "is_correct": True, "feedback": "正确！"},
            {"text": "可以将笔记本上下文 TABLE 下拉菜单设置为 PREVIEW，该菜单专为数据预览设计", "is_correct": False, "feedback": "再试一次"},
            {"text": "可以将笔记本上下文 ROLE 下拉菜单设置为 PUBLIC，该菜单专为数据预览设计", "is_correct": False, "feedback": "再试一次"},
            {"text": "可以右键点击表名并选择 “Table Preview Now” 选项", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "在 SELECT 语句中的 LIMIT 有什么作用？",
        "choices": [
            {"text": "可以用它限制查询返回的行数", "is_correct": True, "feedback": "正确！"},
            {"text": "可以用它快速请求有限数量的表", "is_correct": False, "feedback": "再试一次"},
            {"text": "可以用它快速请求有限数量的列", "is_correct": False, "feedback": "再试一次"},
            {"text": "可以用它快速请求有限数量的 schema", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "此前创建的 ROOT_DEPTH 表应由哪个角色拥有？",
        "choices": [
            {"text": "您的 SPT_LEARNER_RL 角色", "is_correct": True, "feedback": "正确！"},
            {"text": "ACCOUNTADMIN", "is_correct": False, "feedback": "再试一次"},
            {"text": "SYSADMIN", "is_correct": False, "feedback": "再试一次"},
            {"text": "PUBLIC", "is_correct": False, "feedback": "再试一次"},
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