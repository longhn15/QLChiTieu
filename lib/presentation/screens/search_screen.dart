import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_type.dart';
import '../notifiers/transaction_notifier.dart';
import '../notifiers/category_notifier.dart';
import '../../data/services/csv_export_service.dart';
import 'add_transaction_screen.dart';

/// Screen for searching and filtering transactions with CSV export
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  TransactionType? _filterType;
  String? _filterCategoryId;
  List<Transaction> _filteredTransactions = [];
  bool _isExporting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionNotifierProvider);
    final categoriesAsync = ref.watch(categoryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm & Xuất CSV'),
        elevation: 0,
        actions: [
          if (_filteredTransactions.isNotEmpty)
            IconButton(
              icon: _isExporting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.file_download),
              tooltip: 'Xuất CSV',
              onPressed: _isExporting ? null : _exportToCsv,
            ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter section
          Container(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo ghi chú...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => _applyFilters(),
                ),
                const SizedBox(height: 12),

                // Filter buttons
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: 'Ngày',
                        icon: Icons.date_range,
                        selected: _startDate != null || _endDate != null,
                        onTap: _showDateRangeFilter,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: 'Loại',
                        icon: Icons.category,
                        selected: _filterType != null,
                        onTap: _showTypeFilter,
                      ),
                      const SizedBox(width: 8),
                      categoriesAsync.when(
                        data: (categories) => _buildFilterChip(
                          label: 'Danh mục',
                          icon: Icons.label,
                          selected: _filterCategoryId != null,
                          onTap: () => _showCategoryFilter(categories),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      if (_hasActiveFilters()) ...[
                        const SizedBox(width: 8),
                        ActionChip(
                          label: const Text('Xóa bộ lọc'),
                          avatar: const Icon(Icons.clear, size: 18),
                          onPressed: _clearFilters,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Results
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                _applyFiltersToList(transactions);
                
                if (_filteredTransactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Không tìm thấy giao dịch',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Thử điều chỉnh bộ lọc',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return categoriesAsync.when(
                  data: (categories) => Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Tìm thấy ${_filteredTransactions.length} giao dịch',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final transaction = _filteredTransactions[index];
                            final category = categories.firstWhere(
                              (c) => c.id == transaction.categoryId,
                              orElse: () => categories.first,
                            );
                            
                            return _buildTransactionTile(transaction, category);
                          },
                        ),
                      ),
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text('Lỗi: $error')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Lỗi: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      backgroundColor: selected ? Theme.of(context).primaryColor.withOpacity(0.2) : null,
      onPressed: onTap,
    );
  }

  Widget _buildTransactionTile(Transaction transaction, category) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category.getColor().withOpacity(0.2),
          child: Icon(category.getIcon(), color: category.getColor()),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.note != null) Text(transaction.note!),
            Text(
              dateFormat.format(transaction.date),
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        trailing: Text(
          currencyFormat.format(transaction.amount),
          style: TextStyle(
            color: transaction.type == TransactionType.income
                ? Colors.green
                : Colors.red,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: () => _showTransactionDetails(transaction, category),
      ),
    );
  }

  void _applyFilters() {
    setState(() {});
  }

  void _applyFiltersToList(List<Transaction> transactions) {
    _filteredTransactions = transactions.where((transaction) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final query = _searchController.text.toLowerCase();
        if (transaction.note == null || !transaction.note!.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Date range filter - compare with full day range
      if (_startDate != null) {
        // Start date: từ 00:00:00
        final startOfDay = DateTime(_startDate!.year, _startDate!.month, _startDate!.day, 0, 0, 0);
        if (transaction.date.isBefore(startOfDay)) {
          return false;
        }
      }

      if (_endDate != null) {
        // End date: đến 23:59:59
        final endOfDay = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
        if (transaction.date.isAfter(endOfDay)) {
          return false;
        }
      }

      // Type filter
      if (_filterType != null && transaction.type != _filterType) {
        return false;
      }

      // Category filter
      if (_filterCategoryId != null && transaction.categoryId != _filterCategoryId) {
        return false;
      }

      return true;
    }).toList();

    // Sort by date descending
    _filteredTransactions.sort((a, b) => b.date.compareTo(a.date));
  }

  bool _hasActiveFilters() {
    return _startDate != null ||
        _endDate != null ||
        _filterType != null ||
        _filterCategoryId != null ||
        _searchController.text.isNotEmpty;
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _startDate = null;
      _endDate = null;
      _filterType = null;
      _filterCategoryId = null;
    });
  }

  Future<void> _showDateRangeFilter() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _showTypeFilter() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text('Tất cả'),
            trailing: _filterType == null ? const Icon(Icons.check) : null,
            onTap: () {
              setState(() => _filterType = null);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: Colors.green),
            title: const Text('Thu nhập'),
            trailing: _filterType == TransactionType.income ? const Icon(Icons.check) : null,
            onTap: () {
              setState(() => _filterType = TransactionType.income);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.remove_circle_outline, color: Colors.red),
            title: const Text('Chi tiêu'),
            trailing: _filterType == TransactionType.expense ? const Icon(Icons.check) : null,
            onTap: () {
              setState(() => _filterType = TransactionType.expense);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showCategoryFilter(List<dynamic> categories) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text('Tất cả'),
            trailing: _filterCategoryId == null ? const Icon(Icons.check) : null,
            onTap: () {
              setState(() => _filterCategoryId = null);
              Navigator.pop(context);
            },
          ),
          ...categories.map((category) {
            return ListTile(
              leading: Icon(category.getIcon(), color: category.getColor()),
              title: Text(category.name),
              trailing: _filterCategoryId == category.id ? const Icon(Icons.check) : null,
              onTap: () {
                setState(() => _filterCategoryId = category.id);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  void _showTransactionDetails(Transaction transaction, category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }

  Future<void> _exportToCsv() async {
    setState(() => _isExporting = true);

    try {
      final categoriesAsync = ref.read(categoryNotifierProvider);
      await categoriesAsync.when(
        data: (categories) async {
          final file = await CsvExportService.exportTransactionsToCsv(
            _filteredTransactions,
            categories,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã xuất ${_filteredTransactions.length} giao dịch vào thư mục Download'),
                action: SnackBarAction(
                  label: 'Xem',
                  onPressed: () {
                    // Show file path
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Xuất thành công'),
                        content: Text('File đã được lưu tại:\n${file.path}\n\nMở ứng dụng "Files" hoặc "Download" để xem file.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Đóng'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          }
        },
        loading: () {},
        error: (error, _) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lỗi: $error')),
            );
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }
}
