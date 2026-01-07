// qr_utils.dart
import 'package:intl/intl.dart';

// 1. DTO (Data Transfer Object) - Hứng dữ liệu sau khi parse
class TransactionQRData {
  final double? amount;
  final String? note;

  TransactionQRData({this.amount, this.note});
}

// 2. Parser Logic - Tách chuỗi thô thành dữ liệu có ý nghĩa
class QRTransactionParser {
  static TransactionQRData parse(String rawData) {
    if (rawData.isEmpty) return TransactionQRData();

    // Giả định format: "AMOUNT|NOTE" (Ví dụ: 50000|Tiền ăn trưa)
    // Dùng ký tự | để ngăn cách vì ít khi xuất hiện trong tiền hay văn bản thường
    final parts = rawData.split('|');

    double? amount;
    String? note;

    // Xử lý phần tiền (luôn nằm ở vị trí 0)
    if (parts.isNotEmpty) {
      // Xóa các ký tự không phải số trước khi parse để tránh lỗi
      String cleanAmount = parts[0].replaceAll(RegExp(r'[^0-9]'), '');
      amount = double.tryParse(cleanAmount);
    }

    // Xử lý phần ghi chú (nằm ở vị trí 1 - nếu có)
    if (parts.length > 1) {
      note = parts[1].trim();
    }

    return TransactionQRData(amount: amount, note: note);
  }
}

// 3. Helper format tiền tệ (Tận dụng lại code cũ của bạn)
class CurrencyHelper {
  static String format(double value) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return formatter.format(value.toInt()); // Ép về int để mất số .0
  }
  
  static double parse(String formattedString) {
     String clean = formattedString.replaceAll('.', '');
     return double.tryParse(clean) ?? 0;
  }
}