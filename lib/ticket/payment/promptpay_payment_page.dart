import 'dart:async';
import 'package:dnpadmin/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';

class PromptPayPaymentPage extends StatefulWidget {
  final Map<String, dynamic> ticketData;

  const PromptPayPaymentPage({super.key, required this.ticketData});

  @override
  State<PromptPayPaymentPage> createState() => _PromptPayPaymentPageState();
}

class _PromptPayPaymentPageState extends State<PromptPayPaymentPage> {
  // =========================
  // STATE
  // =========================
  static const int _totalSeconds = 600;
  int _remainingSeconds = _totalSeconds;
  Timer? _timer;
  bool _isChecking = false;

  // =========================
  // LIFECYCLE
  // =========================
  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // =========================
  // TIMER
  // =========================
  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _showTimeoutDialog();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String get _timerText {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // =========================
  // BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    final payment = widget.ticketData['payment'] ?? {};
    final booking = widget.ticketData['booking'] ?? {};
    final amount = (payment['amount'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildQRCard(amount),
            const SizedBox(height: 12),
            _buildBookingCard(booking),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  // =========================
  // UI COMPONENTS
  // =========================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('ชำระเงินผ่านพร้อมเพย์'),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    );
  }

  Widget _buildQRCard(double amount) {
    return _Card(
      child: Column(
        children: [
          const Text(
            'สแกน QR Code เพื่อชำระเงิน',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _buildQRPlaceholder(amount),
          const SizedBox(height: 16),
          _TimerBanner(timeText: _timerText, isLow: _remainingSeconds < 180),
          const SizedBox(height: 16),
          _buildHintBox(),
        ],
      ),
    );
  }

  Widget _buildQRPlaceholder(double amount) {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 230, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            '฿${_formatAmount(amount)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildHintBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: AppTheme.primaryColor),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'เปิดแอปธนาคาร แล้วสแกน QR Code',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map booking) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'รายละเอียดการจอง',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _infoRow('เลขที่การจอง', booking['booking_id'] ?? '-'),
          _infoRow('ชื่อผู้จอง', booking['booking_name'] ?? '-'),
          _infoRow('วันที่เข้า', booking['booking_date'] ?? '-'),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 48,
              width: double.infinity,
              child: InkWell(
                onTap: _isChecking ? null : _checkPayment,
                borderRadius: BorderRadius.circular(8),
                child: Ink(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child:
                        _isChecking
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Text(
                              'ตรวจสอบการชำระเงิน',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _showCancelDialog,
              child: const Text('ยกเลิกการชำระเงิน'),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // ACTIONS
  // =========================
  Future<void> _checkPayment() async {
    setState(() => _isChecking = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isChecking = false);
    _goToReceipt();
  }

  void _goToReceipt() {
    widget.ticketData['payment']['status'] = 'PAID';
    widget.ticketData['payment']['paid_at'] = DateTime.now().toIso8601String();
    widget.ticketData['payment']['method'] = 'promptpay';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailPage(ticketData: widget.ticketData),
      ),
    );
  }

  // =========================
  // DIALOGS
  // =========================
  void _showCancelDialog() {
    _simpleDialog(
      title: 'ยกเลิกการชำระเงิน?',
      content: 'คุณต้องการยกเลิกรายการนี้หรือไม่',
      confirmText: 'ยกเลิก',
      onConfirm: () {
        Navigator.pop(context);
        Navigator.pop(context);
      },
    );
  }

  void _showTimeoutDialog() {
    _simpleDialog(
      title: 'หมดเวลา',
      content: 'หมดเวลาชำระเงิน กรุณาทำรายการใหม่',
      confirmText: 'ตกลง',
      onConfirm: () {
        Navigator.pop(context);
        Navigator.pop(context);
      },
    );
  }

  void _simpleDialog({
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(onPressed: onConfirm, child: Text(confirmText)),
            ],
          ),
    );
  }

  // =========================
  // HELPERS
  // =========================
  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    return amount
        .toStringAsFixed(2)
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}

class _TimerBanner extends StatelessWidget {
  final String timeText;
  final bool isLow;

  const _TimerBanner({required this.timeText, required this.isLow});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.schedule,
          size: 20,
          color: isLow ? Colors.red : AppTheme.primaryColor,
        ),
        const SizedBox(width: 8),
        Text(
          timeText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isLow ? Colors.red : AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
