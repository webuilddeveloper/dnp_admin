// lib/pages/scan_page.dart
import 'package:dnpadmin/ticket/mock_data.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool isProcessing = false;
  static const bool USE_MOCK = true;
  static const String API_BASE_URL = "https://your-api.com";

  Future<void> handleQRScan(String qrValue) async {
    setState(() => isProcessing = true);

    try {
      // 1. Parse QR Code
      final Map<String, dynamic> qrData = jsonDecode(qrValue);
      final String ticketId = qrData["id"];

      // 2. ดึงข้อมูลตั๋วจากระบบ
      final ticketData = await _fetchTicketData(ticketId);

      if (ticketData != null) {
        // 3. ไปหน้ารายละเอียด
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TicketDetailPage(ticketData: ticketData),
            ),
          ).then((_) {
            // กลับมาหน้าสแกนแล้วให้สแกนใหม่ได้
            setState(() => isProcessing = false);
          });
        }
      } else {
        _showError("❌ ไม่พบข้อมูลตั๋ว ID: $ticketId");
        setState(() => isProcessing = false);
      }
    } catch (e) {
      _showError("❌ QR Code ไม่ถูกต้อง");
      setState(() => isProcessing = false);
    }
  }

  Future<Map<String, dynamic>?> _fetchTicketData(String ticketId) async {
    if (USE_MOCK) {
      await Future.delayed(const Duration(milliseconds: 500));
      return mockDatabase[ticketId];
    } else {
      try {
        final response = await http
            .get(
              Uri.parse("$API_BASE_URL/ticket/$ticketId"),
              headers: {"Content-Type": "application/json"},
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          return jsonDecode(response.body);
        } else {
          return null;
        }
      } catch (e) {
        _showError("❌ เชื่อมต่อเซิร์ฟเวอร์ไม่ได้");
        return null;
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("สแกนตั๋ว"),
        actions: [
          if (USE_MOCK)
            Chip(
              label: const Text("MOCK MODE", style: TextStyle(fontSize: 10)),
              backgroundColor: Colors.orange[100],
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (isProcessing) return;

              final value = capture.barcodes.first.rawValue;
              if (value == null) return;

              handleQRScan(value);
            },
          ),

          // Overlay กรอบสแกน
          Positioned.fill(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(
                    size: const Size(240, 240),
                    painter: CornerBorderPainter(),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "วาง QR Code ในกรอบเพื่อสแกน",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Loading
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text("กำลังตรวจสอบ..."),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ========================================
// Custom Painter
// ========================================

class CornerBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke;

    const double cornerLength = 40;
    const double radius = 20;

    // Top-left
    canvas.drawArc(
      Rect.fromCircle(center: Offset(radius, radius), radius: radius),
      3.14,
      1.57,
      false,
      paint,
    );
    canvas.drawLine(Offset(radius, 0), Offset(cornerLength, 0), paint);
    canvas.drawLine(Offset(0, radius), Offset(0, cornerLength), paint);

    // Top-right
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width - radius, radius),
        radius: radius,
      ),
      -1.57,
      1.57,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(size.width - cornerLength, 0),
      Offset(size.width - radius, 0),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, radius),
      Offset(size.width, cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(radius, size.height - radius),
        radius: radius,
      ),
      1.57,
      1.57,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height - cornerLength),
      Offset(0, size.height - radius),
      paint,
    );
    canvas.drawLine(
      Offset(radius, size.height),
      Offset(cornerLength, size.height),
      paint,
    );

    // Bottom-right
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width - radius, size.height - radius),
        radius: radius,
      ),
      0,
      1.57,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(size.width - cornerLength, size.height),
      Offset(size.width - radius, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height - cornerLength),
      Offset(size.width, size.height - radius),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
