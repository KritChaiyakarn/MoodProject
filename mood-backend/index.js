const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const { Pool } = require('pg');
const axios = require('axios');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// ตั้งค่า Database
const pool = new Pool({
  user: 'postgres',
  host: 'localhost',
  database: 'mood_tracker_db',
  password: 'krit2548', // รหัสผ่านของคุณ
  port: 5432,
});

// 1. Register
app.post('/register', async (req, res) => {
  const { username, password } = req.body;
  try {
    const result = await pool.query(
      'INSERT INTO users (username, password) VALUES ($1, $2) RETURNING *',
      [username, password]
    );
    res.json({ success: true, user: result.rows[0] });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Username นี้ถูกใช้ไปแล้ว' });
  }
});

// 2. Login
app.post('/login', async (req, res) => {
  const { username, password } = req.body;
  try {
    const result = await pool.query(
      'SELECT * FROM users WHERE username = $1 AND password = $2',
      [username, password]
    );
    if (result.rows.length > 0) {
      res.json({ success: true, user: result.rows[0] });
    } else {
      res.status(401).json({ success: false, message: 'ชื่อผู้ใช้หรือรหัสผิด' });
    }
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server Error' });
  }
});

// --------------------------------------------------------
// 3. Save Mood (Logic ใหม่: 3, 7, 14 ครั้ง)
// --------------------------------------------------------
app.post('/moods', async (req, res) => {
  const { user_id, mood_label, emoji, note, tags } = req.body;
  try {
    let sentiment_score = 0.0;
    let risk_level = 'Normal';
    let sentiment_label = 'Neutral';

    // 1. AI Analysis
    if (note && note.length > 0) {
      try {
        const aiResponse = await axios.post('http://127.0.0.1:5000/analyze', { text: note });
        sentiment_score = aiResponse.data.sentiment_score;
        risk_level = aiResponse.data.risk_level;
        sentiment_label = aiResponse.data.sentiment_label;
      } catch (aiError) {
        console.error("AI Error:", aiError.message);
      }
    }

    // 2. Insert DB
    await pool.query(
      `INSERT INTO mood_logs (user_id, message, selected_emoji, tags, sentiment_score, risk_level, mood_label) 
       VALUES ($1, $2, $3, $4, $5, $6, $7)`,
      [user_id, note, emoji, tags, sentiment_score, risk_level, sentiment_label]
    );

    // 3. Consecutive Logic Check (เช็คย้อนหลัง)
    let alert_type = 'none'; // none, suggest_relaxation, suggest_assessment, force_sos

    if (risk_level === 'High_Risk_Crisis') {
      // ถ้าข้อความปัจจุบันวิกฤต (มีคำว่าตาย) -> SOS ทันที
      alert_type = 'force_sos';
    } else {
      // ดึงประวัติ 14 ครั้งล่าสุด (รวมครั้งนี้ด้วย เพราะเพิ่ง Insert ไป)
      const history = await pool.query(
        'SELECT risk_level, mood_label FROM mood_logs WHERE user_id = $1 ORDER BY created_at DESC LIMIT 14',
        [user_id]
      );
      const logs = history.rows;

      // ฟังก์ชันเช็คว่าเป็นด้านลบหรือไม่ (Negative หรือมีความเสี่ยง)
      const isNegative = (log) => log.risk_level !== 'Normal' || log.mood_label === 'Negative';

      // เช็ค Logic ตามลำดับ (จากหนักไปเบา)
      
      // Case A: 14 ครั้งติด (หนักมาก) -> Force SOS
      if (logs.length >= 14 && logs.slice(0, 14).every(isNegative)) {
        alert_type = 'force_sos';
      }
      // Case B: 7 ครั้งติด (เริ่มหนัก) -> Suggest Assessment
      else if (logs.length >= 7 && logs.slice(0, 7).every(isNegative)) {
        alert_type = 'suggest_assessment';
      }
      // Case C: 3 ครั้งติด (เริ่มเครียด) -> Suggest Relaxation
      else if (logs.length >= 3 && logs.slice(0, 3).every(isNegative)) {
        alert_type = 'suggest_relaxation';
      }
    }

    res.json({ success: true, message: 'บันทึกสำเร็จ', alert_type: alert_type });

  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Save Failed' });
  }
});

// 4. Get Logs
app.get('/moods/:user_id', async (req, res) => {
  const { user_id } = req.params;
  try {
    const result = await pool.query(
      'SELECT * FROM mood_logs WHERE user_id = $1 ORDER BY created_at DESC',
      [user_id]
    );
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Fetch Failed' });
  }
});

// 5. Delete Log
app.delete('/moods/:id', async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query('DELETE FROM mood_logs WHERE id = $1', [id]);
    res.json({ success: true, message: 'ลบข้อมูลสำเร็จ' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'ลบข้อมูลล้มเหลว' });
  }
});

app.listen(3000, () => {
  console.log('Server running on port 3000');
});