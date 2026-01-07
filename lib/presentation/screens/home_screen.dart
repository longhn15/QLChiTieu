import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../notifiers/transaction_notifier.dart';
import '../notifiers/category_notifier.dart';
import '../../domain/entities/transaction_type.dart';
import '../../core/providers.dart';
import '../../data/qrscan/qr_utils.dart';
import 'add_transaction_screen.dart';
import 'add_budget_screen.dart';
import 'statistics_screen.dart';
import 'budget_screen.dart';
import 'search_screen.dart';
import 'category_screen.dart';
import 'qr_scan_screen.dart';

/// Home screen showing overview and recent transactions
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionNotifierProvider);
    final statsAsync = ref.watch(monthlyStatsProvider(_selectedDate));
    final categoriesAsync = ref.watch(categoryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QL Chi tiêu'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: 'Quản lý Danh mục',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CategoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Quét mã QR',
            onPressed: () => _scanQrAndAdd(context),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Tìm kiếm',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            tooltip: 'Ngân sách',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BudgetScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Thống kê',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatisticsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Overview Card
          Container(
            color: Theme.of(context).primaryColor,
            padding: const EdgeInsets.all(20),
            child: statsAsync.when(
              data: (stats) => _buildOverviewCard(context, stats),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text('Lỗi: $error', style: const TextStyle(color: Colors.white)),
            ),
          ),
          
          // Transactions List
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                // Filter transactions by selected month
                final filteredTransactions = transactions.where((t) {
                  return t.date.month == _selectedDate.month && 
                         t.date.year == _selectedDate.year;
                }).toList();

                if (filteredTransactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có giao dịch nào',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nhấn + để thêm giao dịch',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return categoriesAsync.when(
                  data: (categories) => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      final category = categories.firstWhere(
                        (c) => c.id == transaction.categoryId,
                        orElse: () => categories.first,
                      );
                      
                      return _buildTransactionTile(
                        context, ref, transaction, category);
                    },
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransaction(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, Map<String, double> stats) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    
    return Column(
      children: [
        // Month navigation
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              onPressed: () {
                setState(() {
                  _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
                });
              },
            ),
            Text(
              'Tháng ${_selectedDate.month}/${_selectedDate.year}',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              onPressed: _selectedDate.month == DateTime.now().month &&
                      _selectedDate.year == DateTime.now().year
                  ? null
                  : () {
                      setState(() {
                        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
                      });
                    },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          currencyFormat.format(stats['balance']),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              context,
              'Thu nhập',
              stats['income']!,
              Icons.arrow_downward,
              Colors.green[300]!,
            ),
            _buildStatItem(
              context,
              'Chi tiêu',
              stats['expense']!,
              Icons.arrow_upward,
              Colors.red[300]!,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    double amount,
    IconData icon,
    Color color,
  ) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          currencyFormat.format(amount),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionTile(
    BuildContext context,
    WidgetRef ref,
    transaction,
    category,
  ) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category.getColor().withOpacity(0.15),
          child: Icon(
            category.getIcon(),
            color: category.getColor(),
          ),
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
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormat.format(transaction.amount),
              style: TextStyle(
                color: transaction.type == TransactionType.income
                    ? Colors.green
                    : Colors.red,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        onTap: () => _showTransactionOptions(context, ref, transaction),
      ),
    );
  }

  Future<void> _scanQrAndAdd(BuildContext context) async {
    final rawQRResult = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScanScreen()),
    );

    if (rawQRResult == null || rawQRResult is! String) return;

    final data = QRTransactionParser.parse(rawQRResult);
    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(initialData: data),
      ),
    );

    if (mounted && result is String) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    }
  }

  void _showAddTransaction(BuildContext context) {
    final rootContext = context;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
    ).then((result) {
      if (result is String && mounted) {
        ScaffoldMessenger.of(rootContext).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
    });
  }

  void _showTransactionOptions(BuildContext context, WidgetRef ref, transaction) async {
    // Kiểm tra xem có ngân sách cho danh mục này không
    final budgetRepository = ref.read(budgetRepositoryProvider);
    final budget = await budgetRepository.getBudgetByCategoryAndMonth(
      transaction.categoryId,
      transaction.date.month,
      transaction.date.year,
    );

    final rootContext = context;
    showModalBottomSheet(
      context: rootContext,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Chỉnh sửa'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  rootContext,
                  MaterialPageRoute(
                    builder: (context) => AddTransactionScreen(transaction: transaction),
                  ),
                ).then((result) {
                  if (result is String && mounted) {
                    ScaffoldMessenger.of(rootContext).showSnackBar(
                      SnackBar(content: Text(result)),
                    );
                  }
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Xóa'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteDialog(context, transaction);
              },
            ),
            if (budget == null)
              ListTile(
                leading: const Icon(Icons.add_box, color: Colors.green),
                title: const Text('Tạo ngân sách'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddBudgetScreen(date: transaction.date),
                    ),
                  );
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.account_balance_wallet, color: Colors.orange),
                title: const Text('Xem ngân sách'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BudgetScreen(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: const Text('Bạn có chắc muốn xóa giao dịch này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(transactionNotifierProvider.notifier)
                    .deleteTransaction(transaction.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã xóa giao dịch')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
