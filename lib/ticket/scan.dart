import 'dart:convert';
import 'package:dnpadmin/payment/payment.dart';
import 'package:dnpadmin/ticket/mock_data.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';
import 'package:flutter/material.dart';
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
      final bookingId = _extractBookingId(qrValue);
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
    } catch (_) {
      _showError("❌ QR Code ไม่ถูกต้อง");
    }
  }

  String? _extractBookingId(String qrValue) {
    final data = jsonDecode(qrValue);
    return data["booking"]?["booking_id"];
  }

  void _navigate(Map<String, dynamic> ticketData) {
    final isPaid = ticketData["payment"]["status"] == "PAID";

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                isPaid
                    ? TicketDetailPage(ticketData: ticketData)
                    : PaymentPage(ticketData: ticketData),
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
}
