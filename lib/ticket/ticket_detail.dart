// lib/pages/ticket_detail_page.dart
import 'package:dnpadmin/ticket/pos_print.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TicketDetailPage extends StatefulWidget {
  final Map<String, dynamic> ticketData;

  const TicketDetailPage({super.key, required this.ticketData});

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  bool isCheckedIn = false;
  bool isLoading = false;
  bool isPrinting = false;
  // ignore: constant_identifier_names
  static const bool USE_MOCK = true;
  // ignore: constant_identifier_names
  static const String API_BASE_URL = "https://your-api.com";

  Future<void> _performCheckIn() async {
    setState(() => isLoading = true);

    if (USE_MOCK) {
      // Mock Mode
      await Future.delayed(const Duration(milliseconds: 800));
      setState(() {
        isCheckedIn = true;
        isLoading = false;
      });
      _showSuccess("✅ เช็คอินสำเร็จ!");
    } else {
      // Production Mode
      try {
        final response = await http
            .post(
              Uri.parse("$API_BASE_URL/check-in"),
              headers: {"Content-Type": "application/json"},
              body: jsonEncode({"id": widget.ticketData['id']}),
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          setState(() {
            isCheckedIn = true;
            isLoading = false;
          });
          _showSuccess("✅ เช็คอินสำเร็จ!");
        } else {
          setState(() => isLoading = false);
          _showError("❌ เช็คอินไม่สำเร็จ");
        }
      } catch (e) {
        setState(() => isLoading = false);
        _showError("❌ เกิดข้อผิดพลาด: $e");
      }
    }
  }

  Future<void> _printReceipt() async {
    setState(() => isPrinting = true);

    try {
      // สร้างใบเสร็จ
      final receiptText = PosPrinterService.generateReceipt(widget.ticketData);

      // ส่งไปปริ้น
      final success = await PosPrinterService.printText(receiptText);

      if (success) {
        _showSuccess("🖨️ ส่งคำสั่งพิมพ์สำเร็จ!");
      } else {
        _showError("❌ ปริ้นไม่สำเร็จ (เครื่องไม่ตอบกลับ)");
      }
    } catch (e) {
      _showError("❌ เกิดข้อผิดพลาด: $e");
    } finally {
      setState(() => isPrinting = false);
    }
  }

  void _showReceiptPreview() {
    final receiptText = PosPrinterService.generateReceipt(widget.ticketData);

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.receipt_long, color: Colors.blue),
                const SizedBox(width: 8),
                const Text("ตัวอย่างใบเสร็จ"),
              ],
            ),
            content: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  receiptText,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("ปิด"),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _printReceipt();
                },
                icon: const Icon(Icons.print),
                label: const Text("พิมพ์เลย"),
              ),
            ],
          ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายละเอียดตั๋ว")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[700]!, Colors.blue[500]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    isCheckedIn
                        ? Icons.check_circle
                        : Icons.confirmation_number,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isCheckedIn ? "เช็คอินแล้ว" : "รอเช็คอิน",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "ID: ${widget.ticketData['id']}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Detail Cards
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildDetailCard(
                    icon: Icons.person,
                    title: "ชื่อ-นามสกุล",
                    value: widget.ticketData['fullname'] ?? '-',
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailCard(
                    icon: Icons.calendar_today,
                    title: "วันที่",
                    value: widget.ticketData['date'] ?? '-',
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailCard(
                    icon: Icons.description,
                    title: "รายละเอียด",
                    value: widget.ticketData['detail'] ?? '-',
                    color: Colors.green,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ปุ่มเช็คอิน
                  if (!isCheckedIn)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : _performCheckIn,
                        icon:
                            isLoading
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Icon(Icons.check_circle),
                        label: Text(
                          isLoading ? "กำลังเช็คอิน..." : "เช็คอิน",
                          style: const TextStyle(fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                  // ปุ่มพิมพ์ใบเสร็จ (แสดงเมื่อเช็คอินแล้ว)
                  if (isCheckedIn) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isPrinting ? null : _printReceipt,
                        icon:
                            isPrinting
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Icon(Icons.print),
                        label: Text(
                          isPrinting ? "กำลังพิมพ์..." : "พิมพ์ใบเสร็จ",
                          style: const TextStyle(fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: _showReceiptPreview,
                        icon: const Icon(Icons.visibility),
                        label: const Text(
                          "ดูตัวอย่างใบเสร็จ",
                          style: TextStyle(fontSize: 18),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: const BorderSide(color: Colors.blue, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text(
                          "กลับไปสแกนใหม่",
                          style: TextStyle(fontSize: 18),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey[700],
                          side: BorderSide(color: Colors.grey[400]!, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
