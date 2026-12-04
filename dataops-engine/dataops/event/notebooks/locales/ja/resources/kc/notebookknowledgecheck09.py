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
        "prompt": "以前は動作していたSELECT文を実行して、テーブルが存在しないというエラーメッセージが表示された場合、何を確認すべきですか。",
        "choices": [
            {"text": "コンテキストロール", "is_correct": True, "feedback": "そうですね！"},
            {"text": "クラウドプロバイダー", "is_correct": False, "feedback": "やり直す"},
            {"text": "現在のリージョン", "is_correct": False, "feedback": "やり直す"},
            {"text": "コンテキストウェアハウス", "is_correct": False, "feedback": "やり直す"},
            {"text": "左下の名前の下にあるロール", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q2": {
        "prompt": "次のオブジェクトのうち、最も高いコンピューティングパワーを持つのはどれですか。",
        "choices": [
            {"text": "Snowflakeウェアハウス", "is_correct": True, "feedback": "そうですね！"},
            {"text": "Snowflakeデータベース", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeスキーマ", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeシーケンス", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeデータマート", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q3": {
        "prompt": "次のオブジェクトのうち、ストレージコンテナ階層で最も下位に位置するのはどれですか。",
        "choices": [
            {"text": "Snowflakeテーブル", "is_correct": True, "feedback": "そうですね！"},
            {"text": "Snowflakeデータベース", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeスキーマ", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeリージョン", "is_correct": False, "feedback": "やり直す"},
            {"text": "Snowflakeアカウント", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q4": {
        "prompt": "Snowflakeの外部ステージを説明している記述は次のうちどれですか。",
        "choices": [
            {"text": "ステージは、Snowflakeとクラウドフォルダーの間の「窓」を提供できる", "is_correct": True, "feedback": "そうですね！"},
            {"text": "ステージは、テーブル内の各新規行に一意のIDを生成するためのカウンターとして使用できる。開始値と増分を割り当てる", "is_correct": False, "feedback": "やり直す"},
            {"text": "ステージによってデータベースのテーブルをグループ化できる。このために、GARDEN_PLANTSデータベース内に3つのステージを作成した。そのうちの1つはVEGGIESという名前だった", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q5": {
        "prompt": "次のうち、Snowflake CortexのLLMまたはAI関数ではないものはどれですか。",
        "choices": [
            {"text": "AI_CONTENT", "is_correct": True, "feedback": "そうですね！"},
            {"text": "AI_TRANSLATE", "is_correct": False, "feedback": "やり直す"},
            {"text": "SUMMARIZE", "is_correct": False, "feedback": "やり直す"},
            {"text": "AI_PARSE_DOCUMENT", "is_correct": False, "feedback": "やり直す"},
            {"text": "AI_COUNT_TOKENS", "is_correct": False, "feedback": "やり直す"},
            {"text": "AI_COMPLETE", "is_correct": False, "feedback": "やり直す"},
        ],
        "multiselect": False,
        "shuffle_choices": True
    },

    "q6": {
        "prompt": "Snowflake CortexにおけるCOMPLETE()またはAI_COMPLETE()関数の主な目的は何ですか。",
        "choices": [
            {"text": "与えられたプロンプトに基づき、言語モデルからの応答（コンプリーション）を生成すること", "is_correct": True, "feedback": "そうですね！"},
            {"text": "テキストを事前定義されたカテゴリに分類すること", "is_correct": False, "feedback": "やり直す"},
            {"text": "非構造化ドキュメントから構造化データを抽出すること", "is_correct": False, "feedback": "やり直す"},
            {"text": "言語間でテキストを自動翻訳すること", "is_correct": False, "feedback": "やり直す"},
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