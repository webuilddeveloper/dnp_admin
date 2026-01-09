import 'dart:convert';
import 'package:dnpadmin/ticket/payment/payment.dart';
import 'package:dnpadmin/ticket/mock_data.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;

  bool isProcessing = false;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  // =========================
  // QR CREATED
  // =========================
  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen(_onScan);
  }

  // =========================
  // SCAN HANDLER
  // =========================
  Future<void> _onScan(Barcode scanData) async {
    if (isProcessing) return;

    final value = scanData.code;
    if (value == null || value.isEmpty) return;

    setState(() => isProcessing = true);
    await controller?.pauseCamera();

    await _handleQR(value);

    await controller?.resumeCamera();
    if (mounted) setState(() => isProcessing = false);
  }

  // =========================
  // QR LOGIC
  // =========================
  Future<void> _handleQR(String qrValue) async {
    try {
      final data = jsonDecode(qrValue);

      final bookingId = data["booking"]?["booking_id"];
      if (bookingId == null) {
        _showError("❌ QR ไม่มี Booking ID");
        return;
      }

      final ticketData = mockDatabase[bookingId];
      if (ticketData == null) {
        _showError("❌ ไม่พบข้อมูลการจอง");
        return;
      }

      _navigate(ticketData);
    } catch (e) {
      _showError("❌ QR Code ไม่ถูกต้อง");
    }
  }

  // void _navigate(Map<String, dynamic> ticketData) {
  //   final paymentStatus = ticketData["payment"]["status"];
  //   final validityStatus = ticketData["validity"]["status"];

  //   // 1️⃣ หมดอายุ
  //   if (validityStatus == "EXPIRED") {
  //     showExpiredDialog(context, ticketData);
  //     return;
  //   }

  //   // 2️⃣ ยังไม่จ่าย
  //   if (paymentStatus != "PAID") {
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (_) => PaymentPage(ticketData: ticketData)),
  //     );
  //     return;
  //   }

  //   // 3️⃣ เช็คอินแล้ว → เข้าหน้า TicketDetailPage เหมือนเดิม
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => TicketDetailPage(ticketData: ticketData),
  //     ),
  //   );
  // }
  void _navigate(Map<String, dynamic> ticketData) {
    final paymentStatus = ticketData["payment"]["status"];
    final validityStatus = ticketData["validity"]["status"];

    if (validityStatus == "EXPIRED") {
      showExpiredDialog(context, ticketData);
      return;
    }

    if (paymentStatus != "PAID") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PaymentPage(ticketData: ticketData)),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailPage(ticketData: ticketData),
      ),
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanSize = size.width * 0.7;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          QRView(
            key: qrKey,
            onQRViewCreated: _onQRViewCreated,
            onPermissionSet: (ctrl, p) {
              if (!p) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ไม่ได้รับอนุญาตให้ใช้กล้อง')),
                );
              }
            },
            overlay: QrScannerOverlayShape(
              borderColor: Colors.white,
              borderRadius: 12,
              borderLength: 36,
              borderWidth: 6,
              cutOutSize: scanSize,
            ),
          ),

          _instruction(),

          if (isProcessing) _loadingOverlay(),
        ],
      ),
    );
  }

  Widget _instruction() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 80,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.85),
              Colors.black.withOpacity(0.6),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              "วาง QR Code ให้อยู่ในกรอบ",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6),
            Text(
              "ระบบจะสแกนอัตโนมัติ",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 16),
              const Text("กำลังตรวจสอบ...", style: TextStyle(fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // FEEDBACK
  // =========================
  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void showCheckedInDialog(
    BuildContext context,
    Map<String, dynamic> ticketData,
  ) {
    final booking = ticketData['booking'];
    final checkin = ticketData['checkin'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.all(24),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green.shade600,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "เช็คอินสำเร็จ",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow(
                  "Booking ID",
                  booking['booking_id'],
                  // Icons.confirmation_number,
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  "เวลาเช็คอิน",
                  checkin['checkin_time'] ?? "-",
                  // Icons.access_time,
                ),
              ],
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ปิด",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showExpiredDialog(
    BuildContext context,
    Map<String, dynamic> ticketData,
  ) {
    final booking = ticketData['booking'];
    final validity = ticketData['validity'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 40),
                // Icon
                // Icon(
                //   Icons.close_rounded,
                //   size: 48,
                //   color: Colors.red.shade600,
                // ),
                Lottie.asset(
                  'assets/lotties/cancel.json',
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                  // repeat: false, // เล่นครั้งเดียว
                ),
                const SizedBox(height: 24),
                // Title
                const Text(
                  "ตั๋วหมดอายุ",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                // Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    "กรุณาลองใหม่ภายหลัง",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ),
                const SizedBox(height: 32),
                // Info Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _buildInfoRow("Booking ID", booking['booking_id']),
                      const SizedBox(height: 16),
                      _buildInfoRow("วันหมดอายุ", validity['valid_until']),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "ตกลง",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper widget สำหรับแสดงข้อมูล
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
