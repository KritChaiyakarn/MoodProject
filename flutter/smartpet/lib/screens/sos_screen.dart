import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    // 1. ล้างค่าให้เหลือแต่ตัวเลข 0-9 (ตัดขีด - หรือวงเล็บออก)
    final String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    // 2. สร้าง URI
    final Uri launchUri = Uri(scheme: 'tel', path: cleanNumber);
    
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      print("Could not launch $cleanNumber");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("ขอความช่วยเหลือ (SOS)", style: TextStyle(fontWeight: FontWeight.bold)),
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
            // ข้อความนำ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "หน้านี้รวบรวมเบอร์โทรสายด่วนสุขภาพจิต สำหรับผู้ที่ต้องการเพื่อนคู่คิดหรือคำปรึกษา",
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text("สายด่วนสุขภาพจิต", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            
            // สังเกตว่าถึงเราจะใส่ขีดตรงนี้ (-) โปรแกรมก็จะตัดออกให้เองตอนกดโทร
            _buildEmergencyCard(context, "สายด่วนสุขภาพจิต (กรมสุขภาพจิต)", "1323", Colors.redAccent),
            const SizedBox(height: 15),
            _buildEmergencyCard(context, "สมาคมสะมาริตันส์ (ฟังด้วยใจ)", "02-713-6793", Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyCard(BuildContext context, String title, String number, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(number, style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _makePhoneCall(number),
            icon: const Icon(Icons.phone, size: 18, color: Colors.white),
            label: const Text("โทร", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}