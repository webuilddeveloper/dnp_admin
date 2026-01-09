// lib/services/pos_printer_service.dart
import 'package:dnpadmin/services/receipt_lang.dart';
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

  static String t({
    required ReceiptLang lang,
    required String th,
    required String en,
  }) {
    return lang == ReceiptLang.th ? th : en;
  }

  /// สร้างใบเสร็จจากข้อมูลตั๋ว (รูปแบบบิลจริง)
  static String generateReceipt(
    Map<String, dynamic> data, {
    required ReceiptLang lang,
  }) {
    final booking = data['booking'] ?? {};
    final visitors = data['visitors'] ?? {};
    final payment = data['payment'] ?? {};
    final vehicles = data['vehicles'] ?? {};
    final pricing = data['pricing'] ?? {};

    const width = 48;
    final b = StringBuffer();
    final now = DateTime.now();

    // =========================
    // Helpers
    // =========================
    String center(String text) {
      if (text.length >= width) return text;
      final pad = (width - text.length) ~/ 2;
      return ' ' * pad + text + ' ' * (width - text.length - pad);
    }

    String row(String label, String value) {
      final dots = width - label.length - value.length - 2;
      return ' $label${dots > 0 ? '.' * dots : ''} $value';
    }

    String formatDate(dynamic value) {
      if (value == null) return '-';
      try {
        final d = value is DateTime ? value : DateTime.parse(value);
        final buddhistYear = d.year + 543;
        return '${d.day}/${d.month}/$buddhistYear';
      } catch (_) {
        return value.toString();
      }
    }

    // =========================
    // HEADER
    // =========================
    b.writeln('┌${'─' * (width - 2)}┐');
    b.writeln(
      '│${center('🌲 ${t(lang: lang, th: 'อุทยานแห่งชาติ', en: 'NATIONAL PARK')} 🌲')}│',
    );
    b.writeln(
      '│${center(t(lang: lang, th: 'รายละเอียดการเข้าใช้งาน', en: 'VISIT DETAILS'))}│',
    );
    b.writeln('├${'─' * (width - 2)}┤');

    // =========================
    // BOOKING INFO (เหมือน _section("ข้อมูลการจอง"))
    // =========================
    b.writeln(
      '│${center(t(lang: lang, th: 'ข้อมูลการจอง', en: 'BOOKING INFO'))}│',
    );
    b.writeln('│${row('Booking ID', booking['booking_id'] ?? '-')}│');
    b.writeln(
      '│${row(t(lang: lang, th: 'ชื่อผู้จอง', en: 'Name'), booking['booking_name'] ?? '-')}│',
    );
    b.writeln(
      '│${row(t(lang: lang, th: 'วันที่เข้าชม', en: 'Visit Date'), formatDate(booking['booking_date']))}│',
    );
    b.writeln('├${'─' * (width - 2)}┤');

    // =========================
    // VISITORS (จัดกลุ่ม ไทย / ต่างชาติ)
    // =========================
    b.writeln(
      '│${center(t(lang: lang, th: 'ผู้เข้าใช้บริการ', en: 'VISITORS'))}│',
    );

    final thai = visitors['thai'] ?? {};
    final foreign = visitors['foreigner'] ?? {};

    // ---- ไทย ----
    final hasThai =
        (thai['adult'] ?? 0) > 0 ||
        (thai['child'] ?? 0) > 0 ||
        (thai['senior'] ?? 0) > 0;

    if (hasThai) {
      b.writeln('│${row(t(lang: lang, th: 'ไทย', en: 'Thai'), '')}│');

      if ((thai['adult'] ?? 0) > 0) {
        b.writeln(
          '│${row(' - ${t(lang: lang, th: 'ผู้ใหญ่', en: 'Adult')}', thai['adult'].toString())}│',
        );
      }
      if ((thai['child'] ?? 0) > 0) {
        b.writeln(
          '│${row(' - ${t(lang: lang, th: 'เด็ก', en: 'Child')}', thai['child'].toString())}│',
        );
      }
      if ((thai['senior'] ?? 0) > 0) {
        b.writeln(
          '│${row(' - ${t(lang: lang, th: 'ผู้สูงอายุ', en: 'Senior')}', thai['senior'].toString())}│',
        );
      }
    }

    // ---- ต่างชาติ ----
    final hasForeign =
        (foreign['adult'] ?? 0) > 0 || (foreign['child'] ?? 0) > 0;

    if (hasForeign) {
      b.writeln('│${row(t(lang: lang, th: 'ต่างชาติ', en: 'Foreigner'), '')}│');

      if ((foreign['adult'] ?? 0) > 0) {
        b.writeln(
          '│${row(' - ${t(lang: lang, th: 'ผู้ใหญ่', en: 'Adult')}', foreign['adult'].toString())}│',
        );
      }
      if ((foreign['child'] ?? 0) > 0) {
        b.writeln(
          '│${row(' - ${t(lang: lang, th: 'เด็ก', en: 'Child')}', foreign['child'].toString())}│',
        );
      }
    }

    b.writeln('├${'─' * (width - 2)}┤');

    // =========================
    // VEHICLES (เหมือน _buildVehicleSection)
    // =========================
    b.writeln('│${center(t(lang: lang, th: 'ยานพาหนะ', en: 'VEHICLES'))}│');

    if ((vehicles['motorcycle'] ?? 0) > 0) {
      b.writeln(
        '│${row(t(lang: lang, th: 'รถจักรยานยนต์', en: 'Motorcycle'), vehicles['motorcycle'].toString())}│',
      );
    }
    if ((vehicles['car'] ?? 0) > 0) {
      b.writeln(
        '│${row(t(lang: lang, th: 'รถยนต์', en: 'Car'), vehicles['car'].toString())}│',
      );
    }
    if ((vehicles['van'] ?? 0) > 0) {
      b.writeln(
        '│${row(t(lang: lang, th: 'รถตู้', en: 'Van'), vehicles['van'].toString())}│',
      );
    }
    if ((vehicles['bus'] ?? 0) > 0) {
      b.writeln(
        '│${row(t(lang: lang, th: 'รถบัส', en: 'Bus'), vehicles['bus'].toString())}│',
      );
    }

    b.writeln('├${'─' * (width - 2)}┤');

    // =========================
    // PAYMENT (เหมือน _buildPaymentStatus)
    // =========================
    final currency = payment['currency'] ?? 'THB';
    final amount = payment['amount'] ?? 0;

    b.writeln('│${center(t(lang: lang, th: 'การชำระเงิน', en: 'PAYMENT'))}│');
    b.writeln(
      '│${row(t(lang: lang, th: 'สถานะ', en: 'Status'), payment['status'] ?? '-')}│',
    );
    b.writeln(
      '│${row(t(lang: lang, th: 'ยอดเงิน', en: 'Amount'), '$amount $currency')}│',
    );

    b.writeln('├${'─' * (width - 2)}┤');

    // =========================
    // FOOTER
    // =========================
    final printTime =
        '${now.day}/${now.month}/${now.year + 543} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    b.writeln(
      '│${center(t(lang: lang, th: 'พิมพ์เมื่อ $printTime', en: 'Printed $printTime'))}│',
    );
    b.writeln(
      '│${center(t(lang: lang, th: '🙏 ขอบคุณที่มาเยือน 🙏', en: '🙏 Thank You for Visiting 🙏'))}│',
    );
    b.writeln('└${'─' * (width - 2)}┘');

    return b.toString();
  }
}
