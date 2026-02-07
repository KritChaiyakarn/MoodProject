import 'dart:async';
import 'package:flutter/material.dart';

class PmrScreen extends StatefulWidget {
  const PmrScreen({super.key});

  @override
  State<PmrScreen> createState() => _PmrScreenState();
}

class _PmrScreenState extends State<PmrScreen> {
  bool _isActive = false;
  bool _isTensing = false; // true = กำลังเกร็ง, false = กำลังผ่อน
  int _currentStepIndex = 0;
  int _countdown = 0;
  Timer? _timer;

  // รายการกล้ามเนื้อที่จะฝึก (ปรับเพิ่มลดได้)
  final List<Map<String, String>> _muscleGroups = [
    {'part': 'มือและแขน', 'action': 'กำมือแน่นๆ เกร็งแขนทั้งสองข้าง'},
    {'part': 'หน้าผากและตา', 'action': 'เลิกคิ้วสูงๆ และหลับตาปี๋'},
    {'part': 'ปากและกราม', 'action': 'กัดฟันแน่นๆ ยิงฟันกว้างๆ'},
    {'part': 'คอและไหล่', 'action': 'ยกไหล่ขึ้นหาใบหู เกร็งคอ'},
    {'part': 'หน้าท้อง', 'action': 'แขม่วท้อง เกร็งหน้าท้องให้แข็ง'},
    {'part': 'ขาและเท้า', 'action': 'เหยียดขา เกร็งน่อง จิกปลายเท้า'},
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _isActive = true;
      _currentStepIndex = 0;
      _startTensing(); // เริ่มที่การเกร็งก่อน
    });
  }

  void _stopSession() {
    _timer?.cancel();
    setState(() {
      _isActive = false;
      _isTensing = false;
      _countdown = 0;
    });
  }

  // ระยะที่ 1: สั่งให้เกร็ง (5 วินาที)
  void _startTensing() {
    if (_currentStepIndex >= _muscleGroups.length) {
      _finishSession();
      return;
    }

    setState(() {
      _isTensing = true;
      _countdown = 5; // เกร็ง 5 วิ
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        _startRelaxing(); // ครบแล้วไปผ่อนคลาย
      }
    });
  }

  // ระยะที่ 2: สั่งให้ผ่อนคลาย (10 วินาที)
  void _startRelaxing() {
    setState(() {
      _isTensing = false;
      _countdown = 10; // ผ่อน 10 วิ
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() => _currentStepIndex++); // ขยับไปส่วนต่อไป
        _startTensing(); // กลับไปเกร็งส่วนใหม่
      }
    });
  }

  void _finishSession() {
    _stopSession();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("เก่งมาก! 🎉"),
        content: const Text("คุณได้ฝึกผ่อนคลายครบทุกส่วนแล้ว รู้สึกเบาขึ้นไหม?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ตกลง"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ดึงข้อมูลส่วนปัจจุบัน
    final currentMuscle = _isActive 
        ? _muscleGroups[_currentStepIndex] 
        : {'part': 'พร้อมไหม?', 'action': 'กดปุ่มเริ่มเพื่อฝึกคลายกล้ามเนื้อ (PMR)'};

    return Scaffold(
      backgroundColor: _isActive 
          ? (_isTensing ? Colors.orange.shade50 : Colors.green.shade50) 
          : Colors.white,
      appBar: AppBar(
        title: const Text("PMR Therapy"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. วงกลมแสดงสถานะ (เกร็ง/คลาย)
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                width: _isTensing ? 180 : 220, // ตอนผ่อนวงจะใหญ่ขึ้น (หายใจออก)
                height: _isTensing ? 180 : 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isActive
                      ? (_isTensing ? Colors.orangeAccent : Colors.greenAccent)
                      : Colors.grey.shade300,
                  boxShadow: [
                    BoxShadow(
                      color: _isActive 
                          ? (_isTensing ? Colors.orange.withOpacity(0.4) : Colors.green.withOpacity(0.4)) 
                          : Colors.transparent,
                      blurRadius: 30,
                      spreadRadius: 10,
                    )
                  ],
                ),
                child: Center(
                  child: Text(
                    _isActive ? "$_countdown" : "PMR",
                    style: TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: _isActive ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 50),

              // 2. ข้อความสั่งการ
              Text(
                _isActive 
                    ? (_isTensing ? "เกร็ง! 😖" : "ผ่อนคลาย... 😌") 
                    : "Progressive Muscle Relaxation",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _isActive 
                      ? (_isTensing ? Colors.orange[800] : Colors.green[800]) 
                      : Colors.black,
                ),
              ),
              
              const SizedBox(height: 20),

              // 3. ชื่อส่วนอวัยวะ และ ท่าทาง
              Text(
                currentMuscle['part']!,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                currentMuscle['action']!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),

              const Spacer(),

              // 4. ปุ่มควบคุม
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isActive ? _stopSession : _startSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isActive ? Colors.grey : Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(
                    _isActive ? "หยุด" : "เริ่มฝึก",
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}