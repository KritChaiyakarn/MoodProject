import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'sos_screen.dart';
import 'assessment_screen.dart';
import 'breathing_screen.dart';
import 'pmr_screen.dart';

class MoodInputScreen extends StatefulWidget {
  final int userId;

  const MoodInputScreen({super.key, required this.userId});

  @override
  State<MoodInputScreen> createState() => _MoodInputScreenState();
}

class _MoodInputScreenState extends State<MoodInputScreen> {
  int? _selectedMoodIndex;
  final TextEditingController _noteController = TextEditingController();
  
  // IP Address (แก้ตามเครื่องที่ใช้: Android Emulator ใช้ 10.0.2.2, เครื่องจริงใช้ IP คอม)
  final String _baseUrl = 'http://10.0.2.2:3000';

  // รายการ Tags (เริ่มแรกมีค่า Default แต่เพิ่มลบได้ใน Memory)
  // *หมายเหตุ: ถ้าอยากให้จำถาวร ต้องแก้ Database ให้เก็บ Tags ของแต่ละ User เพิ่มเติม
  // แต่ในเวอร์ชันนี้เราจะเก็บไว้ใน List ของหน้านี้ก่อนครับ
  final List<String> _availableTags = [
    "งาน",
    "ความรัก",
    "เงิน",
    "ครอบครัว",
    "การเรียน",
    "สุขภาพ",
    "เพื่อน"
  ];

  // รายการ Tags ที่ถูกเลือกส่งไปบันทึก
  final List<String> _selectedTags = [];

  final List<String> _emojis = ["😢", "😠", "😐", "😄", "😲"];
  final List<String> _moodLabels = ["เศร้า", "โกรธ", "เฉยๆ", "มีความสุข", "ตกใจ"];

  // ฟังก์ชันเลือก/ยกเลิก Tag (Select/Deselect)
  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  // --- ฟังก์ชันเพิ่ม Tag ใหม่ ---
  void _showAddTagDialog() {
    String newTag = "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("เพิ่มแท็กใหม่"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: "เช่น รถติด, ฝนตก"),
            onChanged: (value) => newTag = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ยกเลิก"),
            ),
            ElevatedButton(
              onPressed: () {
                if (newTag.trim().isNotEmpty) {
                  setState(() {
                    _availableTags.add(newTag.trim());
                    _selectedTags.add(newTag.trim()); // เลือกให้เลยอัตโนมัติ
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              child: const Text("เพิ่ม", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // --- ฟังก์ชันลบ Tag (กดค้าง) ---
  void _showDeleteConfirmDialog(String tag) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("ลบแท็ก '$tag'?"),
          content: const Text("คุณต้องการลบแท็กนี้ออกจากรายการหรือไม่?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ยกเลิก"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _availableTags.remove(tag);
                  _selectedTags.remove(tag);
                });
                Navigator.pop(context);
              },
              child: const Text("ลบ", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // ฟังก์ชันบันทึกข้อมูล
  Future<void> _saveData() async {
    if (_selectedMoodIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณาเลือกอารมณ์")),
      );
      return;
    }

    // เตรียมข้อมูล
    final body = jsonEncode({
      'user_id': widget.userId,
      'mood': _moodLabels[_selectedMoodIndex!],
      'note': _noteController.text,
      'tags': _selectedTags, // ส่ง Tags เป็น List
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/moods'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        
        if (!mounted) return;

        // --- Logic ตรวจสอบ Alert จาก Backend (3-7-14 Rule) ---
        // Backend จะส่ง key 'alert_type' กลับมาถ้าเข้าเกณฑ์
        if (data['alert_type'] == 'relaxation') {
          // แจ้งเตือน: เครียด 3 วัน -> ชวนฝึกหายใจ
          _showRiskAlert(
            "คุณดูเครียดติดต่อกันนะ",
            "ลองพักผ่อนด้วยการฝึกหายใจ หรือคลายกล้ามเนื้อไหม?",
            "ลองเลย",
            () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const BreathingScreen())),
            secondaryBtn: "PMR",
            secondaryAction: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const PmrScreen())),
          );

        } else if (data['alert_type'] == 'assessment') {
           // แจ้งเตือน: เครียด 7 วัน -> ชวนทำแบบประเมิน
           _showRiskAlert(
            "เช็คสุขภาพใจกันหน่อย",
            "คุณอารมณ์ไม่ดีมาสักพักแล้ว ลองทำแบบประเมินสั้นๆ ไหม?",
            "ทำแบบประเมิน",
            () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const AssessmentScreen())),
          );

        } else if (data['alert_type'] == 'sos') {
           // แจ้งเตือน: เครียด 14 วัน หรือ มีคำอันตราย -> บังคับไป SOS
           _showRiskAlert(
            "เราเป็นห่วงคุณนะ",
            "ดูเหมือนคุณกำลังแบกรับอะไรหนักๆ ไว้ ปรึกษาผู้เชี่ยวชาญเถอะ",
            "ขอความช่วยเหลือ",
            () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const SosScreen())),
            isForce: true // บังคับกด
          );

        } else {
          // ปกติ: กลับหน้า Home
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("บันทึกสำเร็จ!")));
        }

      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("บันทึกไม่สำเร็จ")));
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("เชื่อมต่อ Server ไม่ได้")));
    }
  }

  // Popup แสดงแจ้งเตือนความเสี่ยง
  void _showRiskAlert(String title, String content, String btnText, VoidCallback onPress, {String? secondaryBtn, VoidCallback? secondaryAction, bool isForce = false}) {
    showDialog(
      context: context,
      barrierDismissible: !isForce, // ถ้า Force ห้ามกดปิดข้างนอก
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontSize: 18)),
          ],
        ),
        content: Text(content),
        actions: [
          if (!isForce) 
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("ไว้ทีหลัง")),
          
          if (secondaryBtn != null)
             TextButton(
               onPressed: secondaryAction,
               child: Text(secondaryBtn),
             ),

          ElevatedButton(
            onPressed: onPress,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text(btnText, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("วันนี้เป็นไงบ้าง?", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. เลือกอารมณ์ (Emojis)
            const Text("ความรู้สึกตอนนี้...", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_emojis.length, (index) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedMoodIndex = index),
                  child: Column(
                    children: [
                      Text(
                        _emojis[index],
                        style: TextStyle(fontSize: 32, color: _selectedMoodIndex == index ? null : Colors.black.withOpacity(0.3)),
                      ),
                      const SizedBox(height: 5),
                      if (_selectedMoodIndex == index)
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle))
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),

            // 2. เลือก Tags (เพิ่ม/ลบได้)
            const Text("เกี่ยวกับเรื่องอะไร?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Loop แสดง Tags ที่มีอยู่
                ..._availableTags.map((tag) => GestureDetector(
                  onLongPress: () => _showDeleteConfirmDialog(tag), // กดค้างเพื่อลบ
                  child: FilterChip(
                    label: Text(tag),
                    selected: _selectedTags.contains(tag),
                    onSelected: (_) => _toggleTag(tag),
                    selectedColor: Colors.black,
                    labelStyle: TextStyle(
                      color: _selectedTags.contains(tag) ? Colors.white : Colors.black
                    ),
                    checkmarkColor: Colors.white,
                    backgroundColor: Colors.grey[100],
                  ),
                )),
                
                // ปุ่ม "เพิ่ม Tag" (+)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16, color: Colors.orange),
                  label: const Text("เพิ่ม", style: TextStyle(color: Colors.orange)),
                  backgroundColor: Colors.orange.shade50,
                  onPressed: _showAddTagDialog, // กดเพื่อเพิ่ม
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 3. เขียน Note
            const Text("จดบันทึกเพิ่มเติม", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "มีอะไรอยากระบายไหม...",
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.orange),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 4. ปุ่ม SAVE
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  "บันทึก",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}