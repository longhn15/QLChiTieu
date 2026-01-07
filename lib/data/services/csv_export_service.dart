import 'dart:io';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/category.dart';

/// Service for exporting transactions to CSV
class CsvExportService {
  static Future<File> exportTransactionsToCsv(
    List<Transaction> transactions,
    List<Category> categories,
  ) async {
    final csvData = <List<dynamic>>[];
    
    // Header row
    csvData.add([
      'Ngày',
      'Danh mục',
      'Loại',
      'Số tiền',
      'Ghi chú',
    ]);

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final currencyFormat = NumberFormat('#,###');

    // Data rows
    for (final transaction in transactions) {
      final category = categories.firstWhere(
        (c) => c.id == transaction.categoryId,
        orElse: () => categories.first,
      );

      csvData.add([
        dateFormat.format(transaction.date),
        category.name,
        transaction.type.toString().split('.').last,
        currencyFormat.format(transaction.amount),
        transaction.note ?? '',
      ]);
    }

    // Convert to CSV string
    final csv = const ListToCsvConverter().convert(csvData);
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'transactions_$timestamp.csv';

    if (Platform.isAndroid) {
      // Android: Save to external storage (accessible via File Manager)
      try {
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          // Navigate to Download folder
          final downloadPath = directory.path.replaceAll('Android/data/com.example.expensetracker/files', 'Download');
          final downloadDir = Directory(downloadPath);
          
          if (!await downloadDir.exists()) {
            await downloadDir.create(recursive: true);
          }
          
          final filePath = '$downloadPath/$fileName';
          final file = File(filePath);
          await file.writeAsString(csv, encoding: utf8);
          return file;
        }
      } catch (e) {
        // Fallback to app directory if external storage fails
      }
      
      // Fallback: use app directory
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(csv, encoding: utf8);
      return file;
    } else {
      // iOS: Use documents directory
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(csv, encoding: utf8);
      return file;
    }
  }

  static Future<String> getExportPath() async {
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Download';
    }
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }
}
