// lib/services/pos_printer_service.dart
import 'package:flutter/services.dart';

class PosPrinterService {
  static const MethodChannel _channel = MethodChannel('pos_printer_a99');

  /// ส่งข้อความไปให้ฝั่ง Android ปริ๊น
  static Future<bool> printText(String text) async {
    try {
      final result = await _channel.invokeMethod<bool>('printText', {
        'text': text,
      });
      return result ?? false;
    } catch (e) {
      print('POS Printer Error: $e');
      return false;
    }
  }

  /// สร้างใบเสร็จจากข้อมูลตั๋ว
  static String generateReceipt(Map<String, dynamic> ticketData) {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return '''
================================
      ใบเสร็จการเช็คอิน
================================

รหัสตั๋ว: ${ticketData['id'] ?? '-'}
ชื่อ-นามสกุล: ${ticketData['fullname'] ?? '-'}
รายละเอียด: ${ticketData['detail'] ?? '-'}

--------------------------------
วันที่งาน: ${ticketData['date'] ?? '-'}
วันที่เช็คอิน: $dateStr
เวลา: $timeStr
--------------------------------

       ขอบคุณที่มาร่วมงาน
       
================================


''';
  }
}
