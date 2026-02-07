import 'package:flutter/material.dart';
import 'sos_screen.dart';
import 'login_screen.dart';
import 'breathing_screen.dart';
import 'pmr_screen.dart';

class MenuScreen extends StatelessWidget {
  final String username;
  const MenuScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("เมนู", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        // เพิ่มปุ่มย้อนกลับตรงนี้ครับ
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context), // กดแล้วกลับหน้า Home
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Header Profile
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.black,
                  child: Icon(Icons.person, size: 35, color: Colors.white),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(username, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Text("สมาชิกทั่วไป", style: TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 30),
          
          // 2. ปุ่ม SOS
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.red.shade100, shape: BoxShape.circle),
              child: const Icon(Icons.sos, color: Colors.red),
            ),
            title: const Text("ขอความช่วยเหลือฉุกเฉิน (SOS)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.redAccent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Colors.red.shade100),
            ),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SosScreen()));
            },
          ),
          
          const SizedBox(height: 20),
          const Text("มุมพักใจ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 10),

          // 3. ปุ่มฝึกหายใจ
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
              child: const Icon(Icons.air, color: Colors.blue),
            ),
            title: const Text("ฝึกหายใจ (Breathing)"),
            subtitle: const Text("ช่วยลดความเครียด ผ่อนคลาย"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const BreathingScreen()));
            },
          ),
          const Divider(),

          // 4. ปุ่มคลายกล้ามเนื้อ (PMR)
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.green.shade100, shape: BoxShape.circle),
              child: const Icon(Icons.accessibility_new, color: Colors.green),
            ),
            title: const Text("คลายกล้ามเนื้อ (PMR)"),
            subtitle: const Text("ลดอาการเกร็งและวิตกกังวล"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PmrScreen()));
            },
          ),
          
          const Divider(),
          const SizedBox(height: 40),

          // 5. ปุ่ม Logout
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: Colors.black),
              label: const Text("ออกจากระบบ", style: TextStyle(color: Colors.black)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.black),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          )
        ],
      ),
    );
  }
}