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
        "prompt": "如果运行过去可以正常执行的 SELECT 语句，现在却收到表不存在的错误消息，应检查什么？",
        "choices": [
            {"text": "上下文角色", "is_correct": True, "feedback": "正确！"},
            {"text": "云服务提供商", "is_correct": False, "feedback": "再试一次"},
            {"text": "当前区域", "is_correct": False, "feedback": "再试一次"},
            {"text": "上下文 warehouse", "is_correct": False, "feedback": "再试一次"},
            {"text": "左下角您姓名下方显示的角色", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "以下哪个对象具有最多计算能力？",
        "choices": [
            {"text": "Snowflake 仓库", "is_correct": True, "feedback": "正确！"},
            {"text": "Snowflake 数据库", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 模式", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 序列", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 数据集市", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "以下哪个对象位于存储容器层次结构的最低层？",
        "choices": [
            {"text": "Snowflake 表", "is_correct": True, "feedback": "正确！"},
            {"text": "Snowflake 数据库", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 模式", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 区域", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 账户", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "以下哪项描述了 Snowflake 中的外部暂存区？",
        "choices": [
            {"text": "暂存区（Stage）可以在 Snowflake 与云文件夹之间提供一个\"窗口\"", "is_correct": True, "feedback": "正确！"},
            {"text": "暂存区（Stage）可以作为计数器，为表中的每一条新行生成唯一 ID。我们会指定起始值和增量", "is_correct": False, "feedback": "再试一次"},
            {"text": "暂存区（Stage）允许我们对数据库表进行分组。为此，我们在 GARDEN_PLANTS 数据库中创建了三个暂存区（Stage）。其中一个名为 VEGGIES", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q5": {
        "prompt": "以下哪一项不是 Snowflake Cortex LLM 或 AI 函数？",
        "choices": [
            {"text": "AI_CONTENT", "is_correct": True, "feedback": "正确！"},
            {"text": "AI_TRANSLATE", "is_correct": False, "feedback": "再试一次"},
            {"text": "SUMMARIZE", "is_correct": False, "feedback": "再试一次"},
            {"text": "AI_PARSE_DOCUMENT", "is_correct": False, "feedback": "再试一次"},
            {"text": "AI_COUNT_TOKENS", "is_correct": False, "feedback": "再试一次"},
            {"text": "AI_COMPLETE", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q6": {
        "prompt": "Snowflake Cortex 中 COMPLETE() 或 AI_COMPLETE() 函数的主要用途是什么？",
        "choices": [
            {"text": "基于给定 prompt，通过语言模型生成响应（completion）", "is_correct": True, "feedback": "正确！"},
            {"text": "将文本分类到预定义类别", "is_correct": False, "feedback": "再试一次"},
            {"text": "从非结构化文档中提取结构化数据", "is_correct": False, "feedback": "再试一次"},
            {"text": "在不同语言之间自动翻译文本", "is_correct": False, "feedback": "再试一次"},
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