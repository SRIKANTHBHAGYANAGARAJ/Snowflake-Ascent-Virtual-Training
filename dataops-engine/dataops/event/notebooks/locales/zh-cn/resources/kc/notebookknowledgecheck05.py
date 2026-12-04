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
        "prompt": "以下关于 Snowflake 仓库的说法，哪一项正确？",
        "choices": [
            {"text": "Snowflake 仓库提供运行查询、加载数据和执行其他任务所需的计算能力", "is_correct": True, "feedback": "正确！"},
            {"text": "Snowflake 仓库类似于 Data Marts，用于保存组织内的数据子集", "is_correct": False, "feedback": "再试一次"},
            {"text": "从功能上看，Snowflake 仓库更像电子表格工作簿，而不是笔记本电脑 CPU", "is_correct": False, "feedback": "再试一次"},
            {"text": "Snowflake 仓库旨在基于 Kimball 和 Inmon 数据仓库理论来存储数据结构", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "横向扩展/缩减（Scaling OUT/BACK）和纵向扩展/缩减（Scaling UP/DOWN）很容易混淆。以下关于 Snowflake 仓库 扩缩容的说法，哪一项正确？",
        "choices": [
            {"text": "将 XS 仓库调整为 M，是纵向扩展（scaling UP）的示例", "is_correct": True, "feedback": "正确！"},
            {"text": "将 XS 仓库调整为 M，是横向扩展（scaling OUT）的示例", "is_correct": False, "feedback": "再试一次"},
            {"text": "当 XS 仓库自动添加集群以应对更高工作负载时，这是纵向扩展（scaling UP）的示例", "is_correct": False, "feedback": "再试一次"},
            {"text": "当 XS 仓库自动添加集群以应对更高工作负载时，这是纵向缩减（scaling DOWN）的示例", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "仓库可以手动纵向扩展（scale UP）或纵向缩减（scale DOWN）。也可以配置为自动横向扩展（scale OUT）。SCALING OUT 的反向操作是什么？",
        "choices": [
            {"text": "横向缩减（Scaling Back）", "is_correct": True, "feedback": "正确！"},
            {"text": "反向扩展（De-Scaling）", "is_correct": False, "feedback": "再试一次"},
            {"text": "移除集群（Shedding Clusters）", "is_correct": False, "feedback": "再试一次"},
            {"text": "纵向缩减（Scaling DOWN）", "is_correct": False, "feedback": "再试一次"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "什么时候应该扩展现有 warehouse 的规模？",
        "choices": [
            {"text": "当您已充分考虑 scaling up 的影响，即每小时使用的 credits 增加时", "is_correct": True, "feedback": "正确！"},
            {"text": "当您感到无聊，觉得试一试会很有趣时", "is_correct": False, "feedback": "再试一次"},
            {"text": "当一位行事随性的同事比更谨慎的同事更大声地要求您这么做时", "is_correct": False, "feedback": "再试一次"},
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