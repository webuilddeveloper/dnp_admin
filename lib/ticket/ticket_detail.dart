import 'package:dnpadmin/services/pos_printer_service.dart';
import 'package:flutter/material.dart';

class TicketDetailPage extends StatefulWidget {
  final Map<String, dynamic> ticketData;

  const TicketDetailPage({super.key, required this.ticketData});

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  bool isLoading = false;
  bool isPrinting = false;

  Map<String, dynamic> get booking => widget.ticketData['booking'];
  Map<String, dynamic> get visitors => widget.ticketData['visitors'];
  Map<String, dynamic> get payment => widget.ticketData['payment'];
  Map<String, dynamic> get checkin => widget.ticketData['checkin'];

  bool get isCheckedIn => checkin['status'] == "CHECKED_IN";

  // =========================
  // CHECK IN
  // =========================
  Future<void> _performCheckIn() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    setState(() {
      checkin['status'] = "CHECKED_IN";
      checkin['checkin_time'] = DateTime.now().toIso8601String();
      isLoading = false;
    });

    _showSuccess("เช็คอินสำเร็จ");
  }

  // =========================
  // PRINT
  // =========================
  Future<void> _printReceipt() async {
    setState(() => isPrinting = true);
    try {
      final receipt = PosPrinterService.generateReceipt(widget.ticketData);
      final success = await PosPrinterService.printText(receipt);

      success ? _showSuccess("พิมพ์ใบเสร็จแล้ว") : _showError("พิมพ์ไม่สำเร็จ");
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => isPrinting = false);
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(title: const Text("ใบเสร็จ"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: _billView(),
      ),
      bottomNavigationBar: _bottomActions(),
    );
  }

  // =========================
  // BILL VIEW (เหมือนใบเสร็จจริง)
  // =========================
  Widget _billView() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: const [
                Text(
                  "อุทยานแห่งชาติ",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text("ใบเสร็จรับเงิน"),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _statusBadge(),
          const Divider(thickness: 1),

          _row("Booking ID", booking['booking_id']),
          _row("ชื่อ", booking['booking_name']),
          _row("วันที่", booking['booking_date']),

          const Divider(),
          _section("ผู้เข้าชม"),

          _visitorRow("คนไทย ผู้ใหญ่", visitors['thai']['adult']),
          _visitorRow("คนไทย เด็ก", visitors['thai']['child']),
          _visitorRow("คนไทย ผู้สูงอายุ", visitors['thai']['senior']),
          _visitorRow("ต่างชาติ ผู้ใหญ่", visitors['foreigner']['adult']),
          _visitorRow("ต่างชาติ เด็ก", visitors['foreigner']['child']),

          const Divider(),
          _row("รวม", "${visitors['total']} คน"),

          const Divider(),
          _section("การชำระเงิน"),
          _row("สถานะ", payment['status']),
          _row("ยอดเงิน", "${payment['amount']} ${payment['currency']}"),

          if (isCheckedIn) ...[
            const Divider(),
            _row("เช็คอินเมื่อ", checkin['checkin_time']),
          ],
        ],
      ),
    );
  }

  Widget _visitorRow(String label, int count) {
    if (count <= 0) return const SizedBox.shrink();
    return _row(label, count.toString());
  }

  Widget _statusBadge() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isCheckedIn ? Colors.green : Colors.orange,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          isCheckedIn ? "CHECKED IN" : "NOT CHECKED IN",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // =========================
  // BOTTOM ACTIONS (POS STYLE)
  // =========================
  Widget _bottomActions() {
    if (!isCheckedIn) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: isLoading ? null : _performCheckIn,
            child: Text(isLoading ? "กำลังเช็คอิน..." : "เช็คอิน"),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("สแกนใหม่"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isPrinting ? null : _printReceipt,
                child: Text(isPrinting ? "กำลังพิมพ์..." : "พิมพ์"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // HELPERS
  // =========================
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _section(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }
}
