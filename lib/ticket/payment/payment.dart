// ignore_for_file: deprecated_member_use
import 'package:dnpadmin/ticket/payment/cash_payment_page.dart';
import 'package:dnpadmin/ticket/payment/promptpay_payment_page.dart';
import 'package:flutter/material.dart';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> ticketData;

  const PaymentPage({super.key, required this.ticketData});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // =========================
  // STATE
  // =========================
  String? selectedMethod;
  bool isProcessing = false;
  bool showDetails = true;

  // =========================
  // PAYMENT METHODS
  // =========================
  final List<Map<String, dynamic>> paymentMethods = [
    {'id': 'qr_payment', 'name': 'QR Payment', 'icon': Icons.qr_code_scanner},
    {'id': 'promptpay', 'name': 'พร้อมเพย์', 'icon': Icons.qr_code_2},
    {'id': 'credit_card', 'name': 'บัตรเครดิต', 'icon': Icons.credit_card},
    {'id': 'cash', 'name': 'เงินสด', 'icon': Icons.payments},
    {'id': 'edc', 'name': 'เครื่อง EDC', 'icon': Icons.point_of_sale},
  ];

  @override
  Widget build(BuildContext context) {
    // =========================
    // DATA
    // =========================
    final booking = widget.ticketData['booking'] ?? {};
    final visitors = widget.ticketData['visitors'] ?? {};
    final payment = widget.ticketData['payment'] ?? {};
    final double amount = (payment['amount'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: Colors.grey[100],

      // =========================
      // APP BAR
      // =========================
      appBar: AppBar(
        title: const Text('ชำระเงิน'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),

      body: Column(
        children: [
          _buildHeader(context, booking, visitors, amount),
          _buildPaymentList(context),
          _buildPayButton(context, amount),
        ],
      ),
    );
  }

  // =========================
  // HEADER
  // =========================
  Widget _buildHeader(
    BuildContext context,
    Map booking,
    Map visitors,
    double amount,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking['booking_id'] ?? '-',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${visitors['total'] ?? 0} คน • ${booking['booking_date'] ?? '-'}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '฿${_formatAmount(amount)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => showDetails = !showDetails),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          showDetails ? 'ซ่อน' : 'ดูเพิ่ม',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        Icon(
                          showDetails
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (showDetails) ...[
            const SizedBox(height: 12),
            Divider(color: Colors.grey[300]),
            _buildInfoRow('ชื่อผู้จอง', booking['booking_name'] ?? '-'),
            if (visitors.isNotEmpty) ...[
              const SizedBox(height: 6),
              const Text(
                'รายละเอียดผู้เข้าชม',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              _buildVisitorRow('คนไทย', visitors['thai'] ?? {}),
              _buildVisitorRow('ต่างชาติ', visitors['foreigner'] ?? {}),
            ],
          ],
        ],
      ),
    );
  }

  // =========================
  // PAYMENT LIST
  // =========================
  Widget _buildPaymentList(BuildContext context) {
    return Expanded(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: paymentMethods.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final method = paymentMethods[index];
          final bool isSelected = selectedMethod == method['id'];

          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              setState(() {
                selectedMethod = method['id'];
              });
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color:
                      isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    method['icon'],
                    size: 28,
                    color:
                        isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey[700],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      method['name'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.black87,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: Theme.of(context).primaryColor,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================
  // PAY BUTTON (FLOW DECISION)
  // =========================
  Widget _buildPayButton(BuildContext context, double amount) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:
              selectedMethod == null
                  ? null
                  : () {
                    switch (selectedMethod) {
                      case 'qr_payment':
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => PromptPayPaymentPage(
                                  ticketData: widget.ticketData,
                                ),
                          ),
                        );
                      case 'promptpay':
                        // Navigator.pushReplacement(...);
                        break;
                      case 'credit_card':
                        // Navigator.pushReplacement(...);
                        break;
                      case 'cash':
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => CashPaymentPage(
                                  ticketData: widget.ticketData,
                                ),
                          ),
                        );
                        break;
                      case 'edc':
                        // Navigator.pushReplacement(...);
                        break;
                    }
                  },
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            height: 48,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color:
                  selectedMethod == null
                      ? Colors.grey.shade400
                      : Theme.of(context).primaryColor,
            ),
            child: Center(
              child: Text(
                selectedMethod == null ? 'เลือกช่องทางชำระเงิน' : 'ชำระเงิน ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // HELPERS
  // =========================
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorRow(String label, Map data) {
    final int adult = data['adult'] ?? 0;
    final int child = data['child'] ?? 0;
    final int senior = data['senior'] ?? 0;

    if (adult + child + senior == 0) return const SizedBox.shrink();

    final parts = <String>[];
    if (adult > 0) parts.add('ผู้ใหญ่ $adult');
    if (child > 0) parts.add('เด็ก $child');
    if (senior > 0) parts.add('ผู้สูงอายุ $senior');

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '• $label',
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
        ),
        Text(parts.join(', '), style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  String _formatAmount(double amount) {
    return amount
        .toStringAsFixed(2)
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}
