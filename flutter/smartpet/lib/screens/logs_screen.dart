import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class LogsScreen extends StatefulWidget {
  final int userId;
  const LogsScreen({super.key, required this.userId});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<dynamic> _allLogs = [];      // เก็บข้อมูลทั้งหมด
  List<dynamic> _filteredLogs = []; // เก็บข้อมูลที่ค้นหาเจอ
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  // เช็ค IP ให้ตรงกับเครื่อง: 10.0.2.2 (Emulator) หรือ IP จริง (Device)
  final String _baseUrl = 'http://10.0.2.2:3000'; 

  @override
  void initState() {
    super.initState();
    _fetchLogs();
    // เพิ่ม Listener เวลาพิมพ์ค้นหา
    _searchController.addListener(_filterLogs);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ฟังก์ชันดึงข้อมูล
  Future<void> _fetchLogs() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/moods/${widget.userId}'));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _allLogs = data;
          _filteredLogs = data; // ตอนแรกให้แสดงทั้งหมด
        });
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Connect Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ฟังก์ชันกรองข้อมูล (Search Logic)
  void _filterLogs() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredLogs = _allLogs;
      } else {
        _filteredLogs = _allLogs.where((log) {
          final message = (log['message'] ?? "").toLowerCase();
          final emoji = (log['selected_emoji'] ?? "").toLowerCase();
          
          // เช็ค Tags (ต้องวนลูปเช็คภายใน List)
          bool tagMatch = false;
          if (log['tags'] != null) {
             // แปลง tags เป็น List<String> ก่อนเช็ค
             List<String> tags = [];
             if (log['tags'] is List) {
               tags = List<String>.from(log['tags']);
             }
             // ถ้ามี tag ไหนตรงกับคำค้นหา
             tagMatch = tags.any((t) => t.toLowerCase().contains(query));
          }

          // คืนค่า true ถ้าเจอใน ข้อความ หรือ อีโมจิ หรือ แท็ก
          return message.contains(query) || emoji.contains(query) || tagMatch;
        }).toList();
      }
    });
  }

  // ฟังก์ชันลบข้อมูล
  Future<void> _deleteLog(int id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: const Text("คุณต้องการลบบันทึกนี้ใช่ไหม?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ยกเลิก", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("ลบ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      final response = await http.delete(Uri.parse('$_baseUrl/moods/$id'));
      
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ลบข้อมูลเรียบร้อยแล้ว')),
        );
        _fetchLogs(); // โหลดข้อมูลใหม่
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ลบไม่สำเร็จ')),
        );
      }
    } catch (e) {
      print("Delete Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("ประวัติอารมณ์", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // --- ช่องค้นหา (Search Bar) ---
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "ค้นหาตาม ข้อความ, #แท็ก หรือ Emoji",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // --- รายการ Logs ---
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredLogs.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 80, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("ไม่พบข้อมูล", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredLogs.length,
                        itemBuilder: (context, index) {
                          final log = _filteredLogs[index];
                          final int logId = log['id'];

                          // แปลงวันที่
                          String formattedDate = "";
                          if (log['created_at'] != null) {
                            DateTime dt = DateTime.parse(log['created_at']).toLocal();
                            formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(dt);
                          }

                          // จัดการ Tags
                          List<dynamic> tags = [];
                          if (log['tags'] != null) {
                             if (log['tags'] is String) {
                                tags = []; 
                             } else {
                                tags = log['tags'];
                             }
                          }

                          // เช็คความเสี่ยง
                          String riskLevel = log['risk_level'] ?? 'Normal';
                          bool hasRisk = riskLevel != 'Normal';

                          return Card(
                            elevation: 1, // ลดเงาลงให้ดูคลีน
                            margin: const EdgeInsets.only(bottom: 12),
                            color: Colors.white, // พื้นหลังขาวตามขอ
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                              // ใส่ขอบสีแดงอ่อนๆ เฉพาะตอนมีความเสี่ยง (เพื่อให้ยังสังเกตเห็นได้)
                              // หรือถ้าไม่เอาเลย ให้แก้เป็น Colors.transparent
                              side: hasRisk 
                                  ? BorderSide(color: Colors.red.shade200, width: 1) 
                                  : BorderSide.none,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header: Emoji + ข้อความ + ปุ่มลบ
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(log['selected_emoji'] ?? "😐", style: const TextStyle(fontSize: 32)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              log['message'] ?? "-", 
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                                        onPressed: () => _deleteLog(logId),
                                      ),
                                    ],
                                  ),
                                  
                                  // ส่วนแสดง Tags
                                  if (tags.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      children: tags.map((tag) => Chip(
                                        label: Text("#$tag", style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                        backgroundColor: Colors.grey[100],
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        side: BorderSide.none, // ไม่มีขอบ Chip
                                      )).toList(),
                                    ),
                                  ],

                                  // ส่วนเตือนความเสี่ยง (ไม่มี Score แล้ว)
                                  if (hasRisk) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50, // พื้นหลังสีแดงจางๆ ให้ข้อความเตือน
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.warning_amber_rounded, color: Colors.red[700], size: 16),
                                          const SizedBox(width: 6),
                                          Text(
                                            "พบความเสี่ยง", // แก้ข้อความตามขอ
                                            style: TextStyle(
                                              color: Colors.red[700], 
                                              fontSize: 12, 
                                              fontWeight: FontWeight.bold
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}