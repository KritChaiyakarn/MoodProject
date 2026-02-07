from flask import Flask, request, jsonify
from transformers import AutoTokenizer, AutoModelForSequenceClassification
import torch
import torch.nn.functional as F
import os

app = Flask(__name__)

# --- Config & Load Model ---
cache_path = "D:/ai_models_cache" 
if not os.path.exists(cache_path):
    os.makedirs(cache_path)

print("⏳ Loading Model (Twitter-XLM-Roberta)...")
model_name = "cardiffnlp/twitter-xlm-roberta-base-sentiment"

try:
    tokenizer = AutoTokenizer.from_pretrained(model_name, cache_dir=cache_path)
    model = AutoModelForSequenceClassification.from_pretrained(model_name, cache_dir=cache_path)
    print("✅ AI Ready! (Standard VADER Thresholds)")
except Exception as e:
    print(f"❌ Model Load Error: {e}")

# --- 🛡️ Safety Logic (Keyword Matching) ---
# ยังคงต้องมีเพื่อดักจับเคสวิกฤต (Suicide/Self-harm)
# แต่จะไม่ไปยุ่งกับการคำนวณเกณฑ์ Positive/Negative ทั่วไป
DANGER_KEYWORDS = [
    'อยากตาย', 'ฆ่าตัวตาย', 'ไม่ไหวแล้ว', 'เบื่อโลก', 
    'หายไปเลย', 'หมดไฟ', 'ท้อแท้', 'ทรมาน'
]

SAFE_PHRASES = ['ไม่อยากตาย', 'ไม่ได้อยากตาย', 'กลัวตาย', 'ล้อเล่น']

def check_danger(text):
    for word in DANGER_KEYWORDS:
        if word in text:
            # Check negation
            is_safe = False
            for safe in SAFE_PHRASES:
                if safe in text:
                    is_safe = True
            if not is_safe:
                return True, word
    return False, None

@app.route('/analyze', methods=['POST'])
def analyze_sentiment():
    try:
        data = request.json
        text = data.get('text', '')

        if not text:
            return jsonify({'error': 'No text provided'}), 400

        # 1. AI Processing
        inputs = tokenizer(text, return_tensors="pt", truncation=True, padding=True)
        with torch.no_grad():
            outputs = model(**inputs)
            probs = F.softmax(outputs.logits, dim=1)
        
        probs_list = probs[0].tolist()
        neg_score = probs_list[0]
        neu_score = probs_list[1]
        pos_score = probs_list[2]

        # 2. Calculate Compound Score (-1 to 1)
        final_score = pos_score - neg_score

        # 3. Check Safety Keywords
        is_danger, danger_word = check_danger(text)
        
        # กรณีเจอคำอันตราย ให้บังคับ Score เป็นลบ (ถ้ามันยังไม่ลบ)
        # เพื่อให้ Logic การตัดเกรดทำงานถูกต้อง
        if is_danger and final_score > -0.05:
            final_score = -0.6 # บังคับให้เข้าเกณฑ์ Negative

        # 4. Standard VADER Thresholds (อ้างอิง Hutto & Gilbert, 2014)
        sentiment_label = "Neutral"
        risk_level = "Normal"

        if final_score >= 0.05:
            sentiment_label = "Positive"
            risk_level = "Normal"
            
        elif final_score <= -0.05:
            sentiment_label = "Negative"
            risk_level = "Risk_Detected" # เจอภาวะอารมณ์ลบ
        
        else:
            sentiment_label = "Neutral"
            risk_level = "Normal"

        # Special Flag สำหรับเคสวิกฤต (Keyword Hit)
        if is_danger:
            risk_level = "High_Risk_Crisis" # แยกพิเศษเฉพาะเจอคำว่าตาย

        return jsonify({
            'text': text,
            'sentiment_score': round(final_score, 4),
            'sentiment_label': sentiment_label, # Positive, Neutral, Negative
            'risk_level': risk_level,           # Normal, Risk_Detected, High_Risk_Crisis
            'audit': {
                'danger_hit': danger_word
            }
        })

    except Exception as e:
        print(f"Error: {e}")
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)