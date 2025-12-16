import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:dnpadmin/ticket/mock_data.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isProcessing = false;

  // ignore: unused_field
  static const bool USE_MOCK = true;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;

    controller.scannedDataStream.listen((scanData) async {
      if (isProcessing) return;

      final value = scanData.code;
      if (value == null || value.isEmpty) return;

      setState(() => isProcessing = true);
      await controller.pauseCamera();

      await handleQRScan(value);

      await controller.resumeCamera();
      if (mounted) {
        setState(() => isProcessing = false);
      }
    });
  }

  Future<void> handleQRScan(String qrValue) async {
    try {
      final Map<String, dynamic> qrData = jsonDecode(qrValue);
      final String ticketId = qrData["id"];

      final ticketData = mockDatabase[ticketId];

      if (ticketData != null && mounted) {
        await Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => TicketDetailPage(ticketData: ticketData),
          ),
        );
      } else {
        _showError("❌ ไม่พบข้อมูลตั๋ว");
      }
    } catch (e) {
      _showError("❌ QR Code ไม่ถูกต้อง");
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("สแกนตั๋ว")),
      body: Stack(
        children: [
          QRView(
            key: qrKey,
            onQRViewCreated: _onQRViewCreated,
            overlay: QrScannerOverlayShape(
              borderColor: Colors.white,
              borderRadius: 12,
              borderLength: 40,
              borderWidth: 6,
              cutOutSize: 240,
            ),
          ),
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
