import 'dart:async';
import 'package:flutter/material.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  // สถานะการทำงาน
  bool _isActive = false;
  String _instruction = "พร้อมไหม?";
  String _subInstruction = "กดปุ่ม 'เริ่ม' เพื่อฝึกหายใจ";
  
  // ตัวแปรควบคุม Animation
  double _circleSize = 150.0; // ขนาดเริ่มต้น
  Color _circleColor = Colors.teal.shade100;
  
  Timer? _timer;
  int _cycleCount = 0; // นับจำนวนรอบ

  @override
  void dispose() {
    _timer?.cancel(); // อย่าลืมหยุด Timer เมื่อออกจากหน้า
    super.dispose();
  }

  // ฟังก์ชันเริ่มวงจรการหายใจ (4-4-4 Box Breathing)
  void _startBreathing() {
    setState(() {
      _isActive = true;
      _cycleCount = 0;
    });
    _runCycle();
  }

  void _stopBreathing() {
    _timer?.cancel();
    setState(() {
      _isActive = false;
      _instruction = "พร้อมไหม?";
      _subInstruction = "กดปุ่ม 'เริ่ม' เพื่อฝึกหายใจ";
      _circleSize = 150.0;
      _circleColor = Colors.teal.shade100;
    });
  }

  void _runCycle() async {
    if (!mounted || !_isActive) return;

    // 1. หายใจเข้า (4 วิ) - วงขยาย + สีฟ้า
    setState(() {
      _instruction = "หายใจเข้า...";
      _subInstruction = "สูดลมหายใจลึกๆ";
      _circleSize = 250.0;
      _circleColor = Colors.blue.shade200;
    });
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted || !_isActive) return;

    // 2. กลั้นหายใจ (4 วิ) - วงคงที่ + สีเหลือง
    setState(() {
      _instruction = "กลั้นหายใจ";
      _subInstruction = "นับ 1... 2... 3... 4...";
      _circleColor = Colors.orange.shade200;
    });
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted || !_isActive) return;

    // 3. หายใจออก (4 วิ) - วงหด + สีเขียว
    setState(() {
      _instruction = "หายใจออก...";
      _subInstruction = "ค่อยๆ ผ่อนลมออกทางปาก";
      _circleSize = 150.0;
      _circleColor = Colors.green.shade200;
    });
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted || !_isActive) return;

    // 4. พักแป๊บนึง (2 วิ) แล้ววนใหม่
    setState(() {
      _instruction = "พัก...";
      _subInstruction = "ทำใจให้สบาย";
      _circleColor = Colors.teal.shade100;
    });
    await Future.delayed(const Duration(seconds: 2));

    if (mounted && _isActive) {
      _cycleCount++;
      _runCycle(); // วนลูป
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // พื้นหลังเปลี่ยนสีอ่อนๆ ตามสถานะ
      backgroundColor: _isActive ? Colors.blue.shade50 : Colors.white,
      
      // --- ปรับ AppBar ให้เหมือนหน้า PMR ---
      appBar: AppBar(
        title: const Text("Breathing Exercise"), // หรือ "ฝึกหายใจ"
        backgroundColor: Colors.transparent, // โปร่งใส
        elevation: 0, // ไม่มีเงา
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black), // ไอคอนกากบาท
          onPressed: () => Navigator.pop(context),
        ),
      ),
      
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- วงกลม Animation ---
            AnimatedContainer(
              duration: const Duration(seconds: 4), // ความสมูทของการขยาย/หด
              curve: Curves.easeInOut, // จังหวะนุ่มนวล
              width: _circleSize,
              height: _circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _circleColor,
                boxShadow: [
                  BoxShadow(
                    color: _circleColor.withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 10,
                  )
                ],
              ),
              child: Center(
                child: _isActive 
                  ? Text("รอบที่\n${_cycleCount + 1}", textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54))
                  : const Icon(Icons.self_improvement, size: 50, color: Colors.white),
              ),
            ),

            const SizedBox(height: 50),

            // --- ข้อความบอกจังหวะ ---
            Text(
              _instruction,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              _subInstruction,
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),

            const Spacer(),

            // --- ปุ่ม Start / Stop ---
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: SizedBox(
                width: 200,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isActive ? _stopBreathing : _startBreathing,
                  style: ElevatedButton.styleFrom(
                    // เปลี่ยนสีปุ่ม: ถ้าทำงานอยู่เป็นสีเทา (เหมือน PMR) ถ้าหยุดอยู่เป็นสีดำ
                    backgroundColor: _isActive ? Colors.grey : Colors.black, 
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_isActive ? Icons.stop : Icons.play_arrow, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _isActive ? "หยุดพัก" : "เริ่ม",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}