import 'package:flutter/material.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  // คำถาม PHQ-9 (แบบคัดกรองภาวะซึมเศร้า 9 ข้อ)
  final List<String> _questions = [
    "1. เบื่อ ไม่สนใจอยากทำอะไร",
    "2. ไม่สบายใจ ซึมเศร้า หรือท้อแท้",
    "3. หลับยาก หรือหลับๆ ตื่นๆ หรือหลับมากไป",
    "4. เหนื่อยง่าย หรือ ไม่ค่อยมีแรง",
    "5. เบื่ออาหาร หรือ กินมากเกินไป",
    "6. รู้สึกไม่ดีกับตัวเอง คิดว่าตัวเองล้มเหลว",
    "7. สมาธิไม่ดี เวลาทำอะไร เช่น ดูโทรทัศน์ ฟังเพลง",
    "8. พูดช้า ทำอะไรช้าลง จนคนอื่นสังเกตเห็นได้",
    "9. คิดทำร้ายตนเอง หรืออยากตาย"
  ];

  // เก็บคำตอบ (Index ข้อ: คะแนน 0-3)
  final Map<int, int> _answers = {};

  int _calculateTotalScore() {
    int total = 0;
    for (var score in _answers.values) {
      total += score;
    }
    return total;
  }

  void _showResult() {
    int score = _calculateTotalScore();
    String result = "";
    String advice = "";
    Color color = Colors.green;

    if (score < 7) {
      result = "ปกติ (Normal)";
      advice = "คุณมีสุขภาพจิตที่ดี หมั่นดูแลรักษาใจต่อไปนะ";
      color = Colors.green;
    } else if (score < 13) {
      result = "ความเครียดระดับเล็กน้อย (Mild)";
      advice = "อาจมีความกังวลใจบ้าง ลองหากิจกรรมผ่อนคลายทำดูนะ";
      color = Colors.yellow.shade800;
    } else if (score < 19) {
      result = "ความเครียดระดับปานกลาง (Moderate)";
      advice = "ควรปรึกษาเพื่อนสนิท หรือคนในครอบครัว เพื่อระบายความในใจ";
      color = Colors.orange;
    } else {
      result = "ความเครียดระดับรุนแรง (Severe)";
      advice = "แนะนำให้ปรึกษาผู้เชี่ยวชาญหรือแพทย์ เพื่อรับคำแนะนำที่เหมาะสม";
      color = Colors.red;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("ผลการประเมิน: $score คะแนน"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(advice, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _answers.clear(); // รีเซ็ตคำตอบ
              });
            },
            child: const Text("ตกลง"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("แบบประเมินสุขภาพใจ (PHQ-9)", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _questions.length + 1, // +1 คือปุ่มส่ง
        itemBuilder: (context, index) {
          if (index == _questions.length) {
            // ปุ่มส่งคำตอบ
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _answers.length == 9 ? _showResult : null, // ต้องตอบครบก่อนปุ่มถึงกดได้
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: const Text("ประมวลผล", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            );
          }

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_questions[index], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Column(
                    children: [0, 1, 2, 3].map((score) {
                      String label = "";
                      if (score == 0) label = "ไม่มีเลย";
                      if (score == 1) label = "มีบางวัน";
                      if (score == 2) label = "บ่อยครั้ง";
                      if (score == 3) label = "ทุกวัน";

                      return RadioListTile<int>(
                        title: Text(label),
                        value: score,
                        groupValue: _answers[index],
                        activeColor: Colors.black,
                        onChanged: (val) {
                          setState(() {
                            _answers[index] = val!;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}