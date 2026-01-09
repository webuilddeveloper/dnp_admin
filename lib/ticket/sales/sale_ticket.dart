import 'package:dnpadmin/theme/app_theme.dart';
import 'package:dnpadmin/ticket/payment/payment.dart';
import 'package:flutter/material.dart';

class SaleTicket extends StatefulWidget {
  const SaleTicket({super.key});

  @override
  State<SaleTicket> createState() => _SaleTicketState();
}

class _SaleTicketState extends State<SaleTicket> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  // Ticket counts
  final Map<String, int> _counts = {
    'adult': 0,
    'child': 0,
    'foreignAdult': 0,
    'foreignChild': 0,
    'motorcycle': 0,
    'car': 0,
    'van': 0,
    'bus': 0,
  };

  // Prices
  final Map<String, double> _prices = {
    'adult': 40,
    'child': 20,
    'foreignAdult': 400,
    'foreignChild': 200,
    'motorcycle': 30,
    'car': 50,
    'van': 100,
    'bus': 200,
  };

  double get totalPrice {
    return _counts.entries.fold(0.0, (sum, entry) {
      return sum + (entry.value * (_prices[entry.key] ?? 0));
    });
  }

  int get totalPeople {
    return (_counts['adult'] ?? 0) +
        (_counts['child'] ?? 0) +
        (_counts['foreignAdult'] ?? 0) +
        (_counts['foreignChild'] ?? 0);
  }

  int get totalVehicles {
    return (_counts['motorcycle'] ?? 0) +
        (_counts['car'] ?? 0) +
        (_counts['van'] ?? 0) +
        (_counts['bus'] ?? 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final thaiMonths = [
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.',
    ];
    return '${date.day} ${thaiMonths[date.month - 1]} ${date.year + 543}';
  }

  void _updateCount(String key, int delta) {
    setState(() {
      _counts[key] = (_counts[key]! + delta).clamp(0, 99);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'จำหน่ายบัตร',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Park Info Card
                    _buildParkCard(),
                    const SizedBox(height: 16),

                    // Name Input
                    _buildNameInput(),
                    const SizedBox(height: 16),

                    // Thai Tickets
                    _buildTicketSection(
                      title: 'บัตรคนไทย',
                      tickets: [
                        _TicketInfo('adult', 'ผู้ใหญ่', Icons.person_outline),
                        _TicketInfo('child', 'เด็ก', Icons.child_care),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Foreign Tickets
                    _buildTicketSection(
                      title: 'บัตรชาวต่างชาติ',
                      tickets: [
                        _TicketInfo(
                          'foreignAdult',
                          'ผู้ใหญ่',
                          Icons.person_outline,
                        ),
                        _TicketInfo('foreignChild', 'เด็ก', Icons.child_care),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Vehicle Tickets
                    _buildTicketSection(
                      title: 'บัตรยานพาหนะ',
                      tickets: [
                        _TicketInfo(
                          'motorcycle',
                          'มอเตอร์ไซค์',
                          Icons.two_wheeler,
                        ),
                        _TicketInfo(
                          'car',
                          'รถยนต์',
                          Icons.directions_car_outlined,
                        ),
                        _TicketInfo(
                          'van',
                          'รถตู้',
                          Icons.airport_shuttle_outlined,
                        ),
                        _TicketInfo(
                          'bus',
                          'รถบัส',
                          Icons.directions_bus_outlined,
                        ),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Bar
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildParkCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.network(
                'https://f.tpkcdn.com/images-720/415761aa30da6a070fc5d70c5f8619b1.jpg',
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Icon(
                      Icons.park_outlined,
                      color: Colors.grey[400],
                      size: 28,
                    ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'อุทยานแห่งชาติเขาใหญ่',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Khao Yai National Park',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextFormField(
        controller: _nameController,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          labelText: 'ชื่อ-นามสกุล',
          hintText: 'กรุณากรอกชื่อ-นามสกุล',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(
            Icons.person_outline,
            color: Colors.grey[600],
            size: 22,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.primaryColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        validator: (value) {
          if (totalPrice > 0 && (value == null || value.isEmpty)) {
            return 'กรุณากรอกชื่อ-นามสกุล';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTicketSection({
    required String title,
    required List<_TicketInfo> tickets,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                letterSpacing: 0.2,
              ),
            ),
          ),

          // Tickets
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children:
                  tickets
                      .map((ticket) => _buildMinimalTicketRow(ticket))
                      .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalTicketRow(_TicketInfo ticket) {
    final count = _counts[ticket.key] ?? 0;
    final price = _prices[ticket.key] ?? 0;
    final isSelected = count > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[50] : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Icon
              Icon(
                ticket.icon,
                size: 20,
                color: isSelected ? Colors.black87 : Colors.grey[600],
              ),
              const SizedBox(width: 12),

              // Label + Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.black87 : Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '฿${price.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Counter
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildCounterButton(
                      icon: Icons.remove,
                      onPressed: () => _updateCount(ticket.key, -1),
                      enabled: count > 0,
                    ),
                    Container(
                      width: 36,
                      alignment: Alignment.center,
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.black87 : Colors.grey[600],
                        ),
                      ),
                    ),
                    _buildCounterButton(
                      icon: Icons.add,
                      onPressed: () => _updateCount(ticket.key, 1),
                      enabled: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool enabled,
  }) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? Colors.black87 : Colors.grey[400],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Summary
              if (totalPeople > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.confirmation_number_outlined,
                        color: Colors.grey[700],
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'บุคคล $totalPeople คน${totalVehicles > 0 ? ' • ยานพาหนะ $totalVehicles คัน' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ยอดรวมทั้งหมด',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '฿${totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: totalPrice > 0 ? _handlePayment : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    disabledBackgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    totalPrice > 0 ? 'ดำเนินการชำระเงิน' : 'กรุณาเลือกบัตร',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: totalPrice > 0 ? Colors.white : Colors.grey[500],
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePayment() {
    if (!_formKey.currentState!.validate()) return;

    final ticketData = {
      'booking': {
        'booking_id': 'TKT${DateTime.now().millisecondsSinceEpoch}',
        'booking_name': _nameController.text,
        'booking_date': _formatDate(DateTime.now()),
      },
      'visitors': {
        'thai': {
          'adult': _counts['adult'],
          'child': _counts['child'],
          'senior': 0,
        },
        'foreigner': {
          'adult': _counts['foreignAdult'],
          'child': _counts['foreignChild'],
          'senior': 0,
        },
        'total':
            _counts['adult']! +
            _counts['child']! +
            _counts['foreignAdult']! +
            _counts['foreignChild']!,
      },
      'vehicles': [
        if (_counts['motorcycle']! > 0)
          {'type': 'motorcycle', 'quantity': _counts['motorcycle']},
        if (_counts['car']! > 0) {'type': 'car', 'quantity': _counts['car']},
        if (_counts['van']! > 0) {'type': 'van', 'quantity': _counts['van']},
        if (_counts['bus']! > 0) {'type': 'bus', 'quantity': _counts['bus']},
      ],

      'payment': {
        'status': 'PENDING',
        'amount': totalPrice,
        'currency': 'THB',
        'method': null,
        'paid_at': null,
      },
      'checkin': {'status': 'NOT_CHECKED_IN', 'checkin_time': null},
      'park': {
        'name': 'อุทยานแห่งชาติเขาใหญ่',
        'name_en': 'Khao Yai National Park',
        'image':
            'https://f.tpkcdn.com/images-720/415761aa30da6a070fc5d70c5f8619b1.jpg',
      },
      'price_detail': _prices,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(ticketData: ticketData),
      ),
    );
  }
}

class _TicketInfo {
  final String key;
  final String label;
  final IconData icon;

  _TicketInfo(this.key, this.label, this.icon);
}
