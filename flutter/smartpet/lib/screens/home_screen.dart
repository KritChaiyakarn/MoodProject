import 'package:flutter/material.dart';
import 'mood_input_screen.dart';
import 'logs_screen.dart';
import 'assessment_screen.dart';
import 'menu_screen.dart'; // <--- Import หน้าใหม่

class HomeScreen extends StatefulWidget {
  final int userId;
  final String username;

  const HomeScreen({super.key, required this.userId, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 1) {
      // หน้า Logs
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LogsScreen(userId: widget.userId)),
      );
    } else if (index == 2) { 
      // หน้า Assessment
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AssessmentScreen()),
      );
    } else if (index == 3) {
      // หน้า Menu (เปลี่ยนจาก SOS เป็น MenuScreen)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MenuScreen(username: widget.username)),
      );
    } else {
      // หน้า Home
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("สวัสดี, ${widget.username}"),
        backgroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: const IconThemeData(color: Colors.black),
        automaticallyImplyLeading: false, // ปิดปุ่ม Back ตรง Home
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("วันนี้เป็นไงบ้าง?", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text("อย่าลืมบันทึกอารมณ์ของคุณนะ", style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Icon(Icons.nights_stay, color: Colors.white, size: 40),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            // ปุ่มบันทึกอารมณ์
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MoodInputScreen(userId: widget.userId)),
                );
              },
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade100, width: 2),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, size: 50, color: Colors.orange),
                    SizedBox(height: 10),
                    Text("บันทึกอารมณ์ใหม่", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        showSelectedLabels: true, // โชว์ Label ด้วยก็ดีครับ
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าหลัก'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'ประวัติ'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_ind_outlined), label: 'ประเมิน'), 
          // เปลี่ยนไอคอนและข้อความตรงนี้เป็นเมนู
          BottomNavigationBarItem(
            icon: Icon(Icons.menu),
            label: 'เมนู',
          ),
        ],
      ),
    );
  }
}