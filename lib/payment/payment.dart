import 'package:flutter/material.dart';
import 'package:dnpadmin/ticket/ticket_detail.dart';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> ticketData;
  const PaymentPage({super.key, required this.ticketData});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? selectedMethod;
  bool isProcessing = false;
  bool showDetails = true;

  final List<PaymentMethod> paymentMethods = [
    PaymentMethod(
      id: 'qr_payment',
      name: 'QR Payment',
      subtitle: 'สแกน QR เพื่อชำระเงิน',
      icon: Icons.qr_code_scanner,
      color: Colors.blue,
    ),
    PaymentMethod(
      id: 'credit_card',
      name: 'บัตรเครดิต',
      subtitle: 'Visa / Master Card',
      icon: Icons.credit_card,
      color: Colors.purple,
    ),
    PaymentMethod(
      id: 'debit',
      name: 'บัตรเดบิต',
      subtitle: 'ชำระผ่านบัตรเดบิต',
      icon: Icons.account_balance_wallet,
      color: Colors.teal,
    ),
    PaymentMethod(
      id: 'edc',
      name: 'เครื่องรูดบัตร EDC',
      subtitle: 'ของธนาคาร',
      icon: Icons.point_of_sale,
      color: Colors.orange,
    ),
    PaymentMethod(
      id: 'alipay',
      name: 'Alipay',
      subtitle: 'ชำระผ่าน Alipay',
      icon: Icons.payment,
      color: Colors.lightBlue,
    ),
    PaymentMethod(
      id: 'wechat',
      name: 'WeChat Pay',
      subtitle: 'ชำระผ่าน WeChat',
      icon: Icons.chat_bubble,
      color: Colors.green,
    ),
    PaymentMethod(
      id: 'promptpay',
      name: 'QR พร้อมเพย์',
      subtitle: 'ณ จุดบริการ',
      icon: Icons.qr_code,
      color: Colors.indigo,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final booking = widget.ticketData['booking'] ?? {};
    final visitors = widget.ticketData['visitors'] ?? {};
    final payment = widget.ticketData['payment'] ?? {};
    final amount = (payment['amount'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('ชำระเงิน'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          // Compact Summary Header
          GestureDetector(
            onTap: () => setState(() => showDetails = !showDetails),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking['booking_id'] ?? '-',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${visitors['total'] ?? 0} คน • ${booking['booking_date'] ?? '-'}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '฿${_formatAmount(amount)}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                showDetails ? 'ซ่อนรายละเอียด' : 'ดูรายละเอียด',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[700],
                                ),
                              ),
                              Icon(
                                showDetails
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                size: 16,
                                color: Colors.blue[700],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (showDetails) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _compactDetailRow('ชื่อ', booking['booking_name'] ?? '-'),
                    if (visitors.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'ผู้เข้าชม',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _visitorCompactRow('คนไทย', visitors['thai'] ?? {}),
                      _visitorCompactRow(
                        'ต่างชาติ',
                        visitors['foreigner'] ?? {},
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // Payment Methods Grid
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'เลือกช่องทางการชำระเงิน',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.1,
                        ),
                    itemCount: paymentMethods.length,
                    itemBuilder:
                        (context, index) =>
                            _buildPaymentCard(paymentMethods[index]),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Button
          _buildBottomButton(amount),
        ],
      ),
    );
  }

  Widget _compactDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        Text(
          value,
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _visitorCompactRow(String category, Map<dynamic, dynamic> data) {
    final adult = data['adult'] ?? 0;
    final child = data['child'] ?? 0;
    final senior = data['senior'] ?? 0;
    final total = adult + child + senior;

    if (total <= 0) return const SizedBox.shrink();

    final details = <String>[];
    if (adult > 0) details.add('ผู้ใหญ่ $adult');
    if (child > 0) details.add('เด็ก $child');
    if (senior > 0) details.add('ผู้สูงอายุ $senior');

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            category,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          Text(
            details.join(', '),
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(PaymentMethod method) {
    final isSelected = selectedMethod == method.id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => selectedMethod = method.id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? method.color : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: method.color.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : [],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: method.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(method.icon, color: method.color, size: 26),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      method.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      method.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: method.color,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton(double amount) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      child: ElevatedButton(
        onPressed:
            selectedMethod == null || isProcessing
                ? null
                : () => _processPayment(amount),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child:
            isProcessing
                ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : Text(
                  selectedMethod == null
                      ? 'กรุณาเลือกช่องทางการชำระเงิน'
                      : 'ชำระเงิน ฿${_formatAmount(amount)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
      ),
    );
  }

  Future<void> _processPayment(double amount) async {
    setState(() => isProcessing = true);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Update payment status to PAID
    final updatedTicketData = Map<String, dynamic>.from(widget.ticketData);
    updatedTicketData['payment']['status'] = 'PAID';
    updatedTicketData['payment']['payment_method'] = _getMethodName(
      selectedMethod!,
    );
    updatedTicketData['payment']['payment_time'] =
        DateTime.now().toIso8601String();

    setState(() => isProcessing = false);

    // Show success dialog
    final shouldPrint = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green[600],
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'ชำระเงินสำเร็จ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'ยอดเงิน ฿${_formatAmount(amount)}',
                  style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('กลับหน้าสแกน'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                ),
                child: const Text('ไปหน้าพิมพ์ใบเสร็จ'),
              ),
            ],
          ),
    );

    if (!mounted) return;

    if (shouldPrint == true) {
      // Navigate to TicketDetailPage with updated data
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TicketDetailPage(ticketData: updatedTicketData),
        ),
      );
    } else {
      // Go back to scan page
      Navigator.pop(context);
    }
  }

  String _getMethodName(String methodId) {
    final method = paymentMethods.firstWhere((m) => m.id == methodId);
    return method.name;
  }

  String _formatAmount(double amount) {
    return amount
        .toStringAsFixed(2)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

class PaymentMethod {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
