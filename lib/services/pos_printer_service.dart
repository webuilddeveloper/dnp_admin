// lib/services/pos_printer_service.dart
import 'package:flutter/services.dart';

class PosPrinterService {
  static const MethodChannel _channel = MethodChannel('printer');

  /// ส่งข้อความไปให้ฝั่ง Android ปริ๊น
  static Future<bool> printText(String text) async {
    try {
      final result = await _channel.invokeMethod<String>('printText', {
        'text': text,
      });
      return result == "พิมพ์สำเร็จ";
    } on PlatformException {
      rethrow;
    }
  }

  /// สร้างใบเสร็จจากข้อมูลตั๋ว (รูปแบบบิลจริง)
  static String generateReceipt(Map<String, dynamic> data) {
    final booking = data['booking'] ?? {};
    final visitors = data['visitors'] ?? {};
    final payment = data['payment'] ?? {};
    final checkin = data['checkin'] ?? {};

    final time = DateTime.now();
    final b = StringBuffer();

    // ===== HEADER =====
    b.writeln('================================');
    b.writeln('');
    b.writeln('       ใบเสร็จเข้าอุทยาน');
    b.writeln('');
    b.writeln('================================');
    b.writeln('');

    // ===== ข้อมูลการจอง =====
    b.writeln('Booking ID  : ${booking['booking_id'] ?? '-'}');
    b.writeln('ชื่อผู้จอง  : ${booking['booking_name'] ?? '-'}');
    b.writeln('วันที่      : ${booking['booking_date'] ?? '-'}');
    b.writeln('');
    b.writeln('================================');
    b.writeln('');

    // ===== ผู้เข้าชม =====
    b.writeln('ผู้เข้าชม');
    b.writeln('--------------------------------');

    final thai = visitors['thai'] ?? {};
    if ((thai['adult'] ?? 0) > 0) {
      b.writeln('คนไทย ผู้ใหญ่       ${thai['adult']}');
    }
    if ((thai['child'] ?? 0) > 0) {
      b.writeln('คนไทย เด็ก          ${thai['child']}');
    }
    if ((thai['senior'] ?? 0) > 0) {
      b.writeln('คนไทย ผู้สูงอายุ    ${thai['senior']}');
    }

    final foreign = visitors['foreigner'] ?? {};
    if ((foreign['adult'] ?? 0) > 0) {
      b.writeln('ต่างชาติ ผู้ใหญ่    ${foreign['adult']}');
    }
    if ((foreign['child'] ?? 0) > 0) {
      b.writeln('ต่างชาติ เด็ก       ${foreign['child']}');
    }

    b.writeln('--------------------------------');
    b.writeln('รวมทั้งหมด          ${visitors['total'] ?? 0} คน');
    b.writeln('');
    b.writeln('================================');
    b.writeln('');

    // ===== การชำระเงิน =====
    b.writeln('การชำระเงิน');
    b.writeln('--------------------------------');
    b.writeln('สถานะ       : ${payment['status'] ?? '-'}');
    b.writeln(
      'ยอดเงิน     : ${payment['amount'] ?? 0} ${payment['currency'] ?? 'THB'}',
    );
    b.writeln('');
    b.writeln('================================');
    b.writeln('');

    // ===== สถานะเช็คอิน =====
    final isCheckedIn = checkin['status'] == 'CHECKED_IN';
    b.writeln('สถานะ       : ${isCheckedIn ? 'เช็คอินแล้ว' : 'รอเช็คอิน'}');

    if (isCheckedIn && checkin['checkin_time'] != null) {
      try {
        final checkinTime = DateTime.parse(checkin['checkin_time']);
        b.writeln(
          'เวลาเช็คอิน : ${checkinTime.day}/${checkinTime.month}/${checkinTime.year} ${checkinTime.hour}:${checkinTime.minute.toString().padLeft(2, '0')}',
        );
      } catch (e) {
        b.writeln('เวลาเช็คอิน : ${checkin['checkin_time']}');
      }
    }

    b.writeln('');
    b.writeln('================================');
    b.writeln('');

    // ===== FOOTER =====
    b.writeln(
      'พิมพ์เมื่อ : ${time.day}/${time.month}/${time.year} ${time.hour}:${time.minute.toString().padLeft(2, '0')}',
    );
    b.writeln('');
    b.writeln('================================');
    b.writeln('');
    b.writeln('   ขอบคุณที่มาเที่ยวอุทยาน');
    b.writeln('');
    b.writeln('================================');

    return b.toString();
  }
}
