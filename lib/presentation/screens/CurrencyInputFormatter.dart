import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    
    // Nếu xóa hết thì trả về rỗng
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // 1. Chỉ giữ lại các số (loại bỏ ký tự không phải số và dấu phẩy cũ)
    String valueToFormat = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Nếu sau khi lọc không còn số nào (tránh lỗi parse)
    if (valueToFormat.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // 2. Định dạng số
    // Sử dụng locale 'en_US' để có dấu phẩy phân cách (1,000,000)
    // Nếu muốn dấu chấm (1.000.000) kiểu VN thì dùng 'vi_VN'
    final formatter = NumberFormat('#,###', 'vi_VN'); 
    String newText = formatter.format(int.parse(valueToFormat));

    // 3. Trả về giá trị mới và đặt con trỏ ở cuối dòng
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}