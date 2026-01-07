import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../notifiers/budget_notifier.dart';
import '../notifiers/category_notifier.dart';
import 'add_budget_screen.dart';

/// Budget management screen
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  DateTime _selectedDate = DateTime.now();
  final Set<String> _deletingBudgetIds = {};

  @override
  Widget build(BuildContext context) {
    final budgetProgressAsync = ref.watch(budgetProgressProvider(_selectedDate));
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Ngân sách'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            color: Theme.of(context).primaryColor,
            padding: const EdgeInsets.all(16),
            child: _buildDateSelector(),
          ),
          
          // Budget list
          Expanded(
            child: budgetProgressAsync.when(
              data: (progressList) {
                if (progressList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.account_balance_wallet, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có ngân sách nào',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nhấn + để thiết lập ngân sách',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return categoriesAsync.when(
                  data: (categories) => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: progressList.length,
                    itemBuilder: (context, index) {
                      final progress = progressList[index];
                      final category = categories.firstWhere(
                        (c) => c.id == progress.budget.categoryId,
                        orElse: () => categories.first,
                      );
                      
                      return _buildBudgetCard(context, progress, category);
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
        onPressed: () => _showAddBudget(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Row(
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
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
    );
  }

  Widget _buildBudgetCard(BuildContext context, BudgetProgress progress, category) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final isDeleting = _deletingBudgetIds.contains(progress.budget.id);
    
    Color progressColor;
    IconData statusIcon;
    String statusText;
    
    switch (progress.status) {
      case BudgetStatus.safe:
        progressColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'An toàn';
        break;
      case BudgetStatus.warning:
        progressColor = Colors.orange;
        statusIcon = Icons.warning;
        statusText = 'Cảnh báo';
        break;
      case BudgetStatus.exceeded:
        progressColor = Colors.red;
        statusIcon = Icons.error;
        statusText = 'Vượt hạn mức';
        break;
    }

    return Opacity(
      opacity: isDeleting ? 0.5 : 1.0,
      child: IgnorePointer(
        ignoring: isDeleting,
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            onTap: () => _showBudgetDetails(context, progress, category),
            onLongPress: () => _showDeleteDialog(context, progress.budget),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category header
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(category.colorValue).withOpacity(0.2),
                    child: Icon(IconData(category.iconCodePoint, fontFamily: 'MaterialIcons'), 
                        color: Color(category.colorValue), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(statusIcon, size: 16, color: progressColor),
                            const SizedBox(width: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                color: progressColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${progress.percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: progressColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (progress.percentage / 100).clamp(0.0, 1.0),
                  minHeight: 12,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
              const SizedBox(height: 12),
              
              // Amount details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Đã chi',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        currencyFormat.format(progress.spent),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Còn lại',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        currencyFormat.format(progress.remaining),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: progress.remaining < 0 ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Ngân sách',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        currencyFormat.format(progress.budget.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddBudget(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddBudgetScreen(date: _selectedDate),
      ),
    );
  }

  void _showBudgetDetails(BuildContext context, BudgetProgress progress, category) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final outerContext = context;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(category.getIcon(), color: category.getColor()),
            const SizedBox(width: 8),
            Text(category.name),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Ngân sách', currencyFormat.format(progress.budget.amount)),
            _buildDetailRow('Đã chi', currencyFormat.format(progress.spent)),
            _buildDetailRow('Còn lại', currencyFormat.format(progress.remaining)),
            _buildDetailRow('Tỷ lệ', '${progress.percentage.toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showDeleteDialog(outerContext, progress.budget);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddBudgetScreen(
                    date: _selectedDate,
                    budget: progress.budget,
                  ),
                ),
              );
            },
            child: const Text('Chỉnh sửa'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, budget) {
    final now = DateTime.now();
    final isCurrentMonth = budget.month == now.month && budget.year == now.year;
    final warningText = isCurrentMonth
        ? 'Ngân sách tháng ${budget.month}/${budget.year} còn hiệu lực. Xóa sẽ bỏ giới hạn chi tiêu tháng này.'
        : 'Bạn có chắc chắn muốn xóa ngân sách này? Hành động này không thể hoàn tác.';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 48),
        title: const Text('Xác nhận xóa ngân sách'),
        content: Text(
          warningText,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _deletingBudgetIds.add(budget.id));
              var success = false;
              try {
                await ref.read(budgetNotifierProvider.notifier).deleteBudget(budget.id);
                success = true;
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã xóa ngân sách'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Không thể xóa ngân sách. Vui lòng thử lại.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                // Nếu xóa thành công, card sẽ biến mất khi state reload; giữ trạng thái mờ cho đến khi rebuild.
                // Nếu thất bại, trả lại trạng thái tương tác.
                if (!success && mounted) {
                  setState(() => _deletingBudgetIds.remove(budget.id));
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
