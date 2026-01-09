// ignore_for_file: deprecated_member_use

import 'package:dnpadmin/services/pos_printer_service.dart';
import 'package:dnpadmin/services/receipt_lang.dart';
import 'package:dnpadmin/theme/app_theme.dart';
import 'package:dnpadmin/widget/decoration.dart';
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

  // =========================
  // DATA
  // =========================
  Map<String, dynamic> get booking => widget.ticketData['booking'] ?? {};
  Map<String, dynamic> get visitors => widget.ticketData['visitors'] ?? {};
  Map<String, dynamic> get payment => widget.ticketData['payment'] ?? {};
  Map<String, dynamic> get checkin => widget.ticketData['checkin'] ?? {};
  Map<String, dynamic> get checkout => widget.ticketData['checkout'] ?? {};

  bool get isCheckedIn => checkin['status'] == "CHECKED_IN";
  bool get isCheckedOut => checkout['status'] == "CHECKED_OUT";
  bool get isPaid => payment['status'] == 'PAID';

  // =========================
  // CHECK IN
  // =========================
  Future<void> _performCheckIn() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      setState(() {
        widget.ticketData['checkin'] = {
          'status': "CHECKED_IN",
          'checkin_time': DateTime.now().toIso8601String(),
        };
        isLoading = false;
      });

      _showSuccess("เช็คอินสำเร็จ");
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showError("เกิดข้อผิดพลาด: ${e.toString()}");
    }
  }

  // =========================
  // CHECK OUT
  // =========================
  Future<void> _performCheckout() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      setState(() {
        widget.ticketData['checkout'] = {
          'status': "CHECKED_OUT",
          'checkout_time': DateTime.now().toIso8601String(),
        };
        isLoading = false;
      });

      _showSuccess("เช็คเอาท์เรียบร้อย");
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showError("เกิดข้อผิดพลาด: ${e.toString()}");
    }
  }

  // =========================
  // PRINT
  // =========================
  Future<void> _printReceipt({required ReceiptLang lang}) async {
    if (!mounted) return;

    setState(() => isPrinting = true);

    try {
      final receipt = PosPrinterService.generateReceipt(
        widget.ticketData,
        lang: lang,
      );
      final success = await PosPrinterService.printText(receipt);

      if (!mounted) return;

      success ? _showSuccess("พิมพ์ใบเสร็จแล้ว") : _showError("พิมพ์ไม่สำเร็จ");
    } catch (e, stack) {
      if (!mounted) return;

      // สำหรับ developer
      debugPrint("Print receipt error: $e");
      debugPrintStack(stackTrace: stack);

      // สำหรับ user
      _showError("ไม่สามารถพิมพ์ใบเสร็จได้ กรุณาลองใหม่อีกครั้ง");
    } finally {
      if (mounted) setState(() => isPrinting = false);
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        title: const Text("รายละเอียดตั๋ว"),
        centerTitle: true,
        actions: _buildAppBarActions(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: _billView(),
      ),
      bottomNavigationBar: _bottomActions(),
    );
  }

  // =========================
  // APP BAR ACTIONS
  // =========================
  List<Widget>? _buildAppBarActions() {
    if (!isCheckedIn || isCheckedOut) return null;

    return [
      PopupMenuButton<String>(
        color: Colors.white,
        onSelected: (value) {
          switch (value) {
            case 'print':
              _showSelectLanguageDialog();
              break;
            case 'checkout':
              _confirmCheckout();
              break;
          }
        },
        itemBuilder:
            (_) => const [
              PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print, size: 20),
                    SizedBox(width: 8),
                    Text("พิมพ์ใบเสร็จ"),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'checkout',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      size: 20,
                      color: Colors.red,
                      fontWeight: FontWeight.w400,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "เช็คเอาท์",
                      style: TextStyle(
                        color: Colors.red,

                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
      ),
    ];
  }

  // =========================
  // BILL VIEW
  // =========================
  Widget _billView() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
            child: Column(
              children: [
                const Text(
                  "อุทยานแห่งชาติ",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "รายละเอียดการเข้าใช้งาน",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _statusBadge(),
          const Divider(height: 24),

          // Booking Info
          _section("ข้อมูลการจอง"),
          _row("Booking ID", booking['booking_id']?.toString() ?? '-'),
          _row("ชื่อผู้จอง", booking['booking_name']?.toString() ?? '-'),
          _row("วันที่จอง", booking['booking_date']?.toString() ?? '-'),

          const Divider(height: 24),

          // Visitors
          _section("ผู้เข้าใช้บริการ"),
          const SizedBox(height: 8),
          _buildVisitorSection(),
          const SizedBox(height: 16),

          // _row("รวมทั้งหมด", "${visitors['total'] ?? 0} คน", isTotal: true),
          _section("ยานพาหนะ"),
          _buildVehicleSection(),

          const Divider(height: 24),

          // Payment
          _section("การชำระเงิน"),
          _buildPaymentStatus(),
          _row(
            "ยอดเงิน",
            "${payment['amount'] ?? 0} ${payment['currency'] ?? 'THB'}",
            isTotal: true,
          ),

          // Check-in/out times
          if (isCheckedIn) ...[
            const Divider(height: 24),
            _section("ประวัติการเข้า-ออก"),
            _row("เช็คอินเมื่อ", _formatDateTime(checkin['checkin_time'])),
            if (isCheckedOut)
              _row(
                "เช็คเอาท์เมื่อ",
                _formatDateTime(checkout['checkout_time']),
              ),
          ],
        ],
      ),
    );
  }

  // =========================
  // VISITOR SECTION
  // =========================
  Widget _buildVisitorSection() {
    final thaiVisitors = visitors['thai'] as Map<String, dynamic>? ?? {};
    final foreignVisitors =
        visitors['foreigner'] as Map<String, dynamic>? ?? {};

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text('ไทย', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        SizedBox(height: 4),
        _visitorRow(" - ผู้ใหญ่", thaiVisitors['adult'] as int? ?? 0),
        _visitorRow(" - เด็ก", thaiVisitors['child'] as int? ?? 0),
        _visitorRow(" - ผู้สูงอายุ", thaiVisitors['senior'] as int? ?? 0),
        Align(
          alignment: AlignmentGeometry.centerLeft,
          child: Text(
            'ต่างชาติ',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(height: 4),
        _visitorRow(" - ผู้ใหญ่", foreignVisitors['adult'] as int? ?? 0),
        _visitorRow(" - เด็ก", foreignVisitors['child'] as int? ?? 0),
      ],
    );
  }

  // =========================
  // VEHICLE SECTION
  // =========================
  Widget _buildVehicleSection() {
    final List vehicles = widget.ticketData['vehicles'] ?? [];

    int getQty(String type) {
      final item = vehicles.firstWhere(
        (v) => v['type'] == type,
        orElse: () => {'quantity': 0},
      );
      return item['quantity'] ?? 0;
    }

    return Column(
      children: [
        _visitorRow(' - รถจักรยานยนต์', getQty('motorcycle')),
        _visitorRow(' - รถยนต์', getQty('car')),
        _visitorRow(' - รถตู้', getQty('van')),
        _visitorRow(' - รถบัส', getQty('bus')),
      ],
    );
  }

  // =========================
  // PAYMENT STATUS
  // =========================
  Widget _buildPaymentStatus() {
    final status = payment['status']?.toString() ?? 'PENDING';
    Color statusColor;
    String statusText;

    switch (status) {
      case 'PAID':
        statusColor = Colors.green;
        statusText = 'ชำระแล้ว';
        break;
      case 'PENDING':
        statusColor = Colors.orange;
        statusText = 'รอชำระ';
        break;
      case 'CANCELLED':
        statusColor = Colors.red;
        statusText = 'ยกเลิก';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Expanded(child: Text("สถานะ")),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // STATUS BADGE
  // =========================
  Widget _statusBadge() {
    Color color;
    String text;
    IconData icon;

    if (isCheckedOut) {
      color = Colors.red;
      text = "เช็คเอาท์แล้ว";
      icon = Icons.logout;
    } else if (isCheckedIn) {
      color = Colors.green;
      text = "เช็คอินแล้ว";
      icon = Icons.check_circle;
    } else {
      color = AppTheme.thirdColor;
      text = "ยังไม่เช็คอิน";
      icon = Icons.pending;
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // BOTTOM ACTIONS
  // =========================
  Widget _bottomActions() {
    // 🔴 ถ้ายังไม่ชำระเงิน
    if (!isPaid) {
      return _buildUnpaidSection();
    }

    // 🟡 ชำระเงินแล้ว แต่ยังไม่เช็คอิน
    if (!isCheckedIn) {
      return _buildCheckInSection();
    }

    // 🟢 เช็คอินแล้ว (รอพิมพ์บัตรหรือเช็คเอาท์)
    if (isCheckedIn && !isCheckedOut) {
      return _buildCheckedInSection();
    }

    // ⚫ เช็คเอาท์แล้ว
    if (isCheckedOut) {
      return _buildCheckedOutSection();
    }

    return const SizedBox.shrink();
  }

  Widget _buildUnpaidSection() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade300),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'ยังไม่ได้ชำระเงิน',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckInSection() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ข้อมูลการชำระเงิน
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ชำระเงินแล้ว',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (payment['paid_at'] != null)
                          Text(
                            'เมื่อ ${_formatDateTime(payment['paid_at'])}',
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ปุ่มเช็คอิน
            SizedBox(
              height: 48,
              child: buttonApp(
                title:
                    isLoading ? "กำลังเช็คอิน..." : "เช็คอิน - อนุญาตให้เข้า",
                onTap: isLoading ? () {} : () => _performCheckIn(),
                color: Theme.of(context).primaryColor,
              ),
            ),

            const SizedBox(height: 8),

            // ปุ่มยกเลิก/กลับ
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckedInSection() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ปุ่มสแกนใหม่
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 24,
                ),
              ),
              child: Text(
                'สแกนใหม่',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ),

            // แถว: เช็คเอาท์ + พิมพ์บัตร
            Row(
              children: [
                // 🔴 เช็คเอาท์
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _confirmCheckout,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.logout, size: 20),
                      label: const Text(
                        "เช็คเอาท์",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // 🟢 พิมพ์บัตร
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: isPrinting ? null : _showSelectLanguageDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon:
                          isPrinting
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Icon(Icons.print, size: 20),
                      label: Text(
                        isPrinting ? "กำลังพิมพ์..." : "พิมพ์บัตร",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckedOutSection() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container(
            //   padding: const EdgeInsets.all(12),
            //   margin: const EdgeInsets.only(bottom: 12),
            //   decoration: BoxDecoration(
            //     color: Colors.grey[200],
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   child: Row(
            //     children: [
            //       Icon(Icons.logout, color: Colors.grey.shade700),
            //       const SizedBox(width: 12),
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             Text(
            //               'เช็คเอาท์แล้ว',
            //               style: TextStyle(
            //                 color: Colors.grey.shade700,
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //             if (checkout['checkout_time'] != null)
            //               Text(
            //                 'เมื่อ ${_formatDateTime(checkout['checkout_time'])}',
            //                 style: TextStyle(
            //                   color: Colors.grey.shade600,
            //                   fontSize: 12,
            //                 ),
            //               ),
            //           ],
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // SizedBox(
            //   height: 52,
            //   child: buttonApp(
            //     title: "กลับหน้าหลัก",
            //     onTap:
            //         () => Navigator.of(
            //           context,
            //         ).popUntil((route) => route.isFirst),
            //     color: Colors.grey.shade600,
            //   ),
            // ),
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 24,
                ),
              ),
              child: Text(
                'กลับหน้าหลัก',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // FORMAT DATE TIME
  // =========================
  // =========================
  // FORMAT DATE TIME (แบบไม่ใช้ intl)
  // =========================
  String _formatDateTime(dynamic dateTimeValue) {
    if (dateTimeValue == null) return '-';

    try {
      DateTime dateTime;

      if (dateTimeValue is String) {
        dateTime = DateTime.parse(dateTimeValue);
      } else if (dateTimeValue is DateTime) {
        dateTime = dateTimeValue;
      } else {
        return '-';
      }

      final buddhistYear = dateTime.year + 543;
      final day = dateTime.day.toString();
      final month = dateTime.month.toString();
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');

      return '$day/$month/$buddhistYear $hour:$minute น.';
    } catch (e) {
      debugPrint('Error formatting date: $e');
      return '-';
    }
  }

  // =========================
  // CONFIRM CHECKOUT
  // =========================
  void _confirmCheckout() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.logout, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  "ยืนยันเช็คเอาท์",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: const Text(
              "ต้องการเช็คเอาท์รายการนี้ใช่หรือไม่",
              style: TextStyle(fontSize: 15),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("ยกเลิก"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _performCheckout();
                      },
                      child: const Text(
                        "ยืนยัน",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  // =========================
  // HELPERS
  // =========================
  Widget _row(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
                fontSize: isTotal ? 15 : 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isTotal ? 15 : 14,
              color: isTotal ? Theme.of(context).primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _visitorRow(String label, int count) {
    if (count <= 0) return const SizedBox.shrink();
    return _row(label, count.toString());
  }

  Widget _section(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // =========================
  // SELECT LANGUAGE
  // =========================
  void _showSelectLanguageDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    "เลือกภาษาสำหรับพิมพ์บัตร",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Options
                  _buildLanguageOption(
                    flag: "🇹🇭",
                    title: "ภาษาไทย",
                    subtitle: "Thai Language",
                    onTap: () {
                      Navigator.pop(context);
                      _printReceipt(lang: ReceiptLang.th);
                    },
                  ),

                  Divider(height: 1, color: Colors.grey[200]),

                  _buildLanguageOption(
                    flag: "🇬🇧",
                    title: "English",
                    subtitle: "English Language",
                    onTap: () {
                      Navigator.pop(context);
                      _printReceipt(lang: ReceiptLang.en);
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildLanguageOption({
    required String flag,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Flag
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(flag, style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
