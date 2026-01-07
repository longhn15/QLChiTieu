import 'package:expensetracker/presentation/screens/CurrencyInputFormatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_type.dart';
import '../../domain/entities/category.dart';
import '../notifiers/transaction_notifier.dart';
import '../notifiers/category_notifier.dart';
import 'package:intl/intl.dart';
import '../../core/providers.dart';
import 'add_budget_screen.dart';
import '../../data/qrscan/qr_utils.dart';

/// Screen for adding or editing a transaction
class AddTransactionScreen extends ConsumerStatefulWidget {
  final Transaction? transaction;
  final TransactionQRData? initialData;

  const AddTransactionScreen({super.key, this.transaction, this.initialData});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  TransactionType _type = TransactionType.expense;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      double soTienCanSua = widget.transaction!.amount;
      if (soTienCanSua > 0) {
        final formatter = NumberFormat('#,###', 'vi_VN');
        final formattedString = formatter.format(soTienCanSua.toInt());
        _amountController.text = formattedString;
      }
      _noteController.text = widget.transaction!.note ?? '';
      _type = widget.transaction!.type;
      _selectedDate = widget.transaction!.date;
      return;
    }

    // Prefill khi được truyền dữ liệu từ QR
    final qrData = widget.initialData;
    if (qrData != null) {
      if ((qrData.amount ?? 0) > 0) {
        final formatter = NumberFormat('#,###', 'vi_VN');
        _amountController.text = formatter.format(qrData.amount!.toInt());
      }
      if ((qrData.note ?? '').isNotEmpty) {
        _noteController.text = qrData.note!;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = _type == TransactionType.expense
        ? ref.watch(expenseCategoriesProvider)
        : ref.watch(incomeCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Thêm giao dịch' : 'Sửa giao dịch'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Loại giao dịch', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<TransactionType>(
                      segments: const [
                        ButtonSegment(
                          value: TransactionType.expense,
                          label: Text('Chi tiêu'),
                          icon: Icon(Icons.remove_circle_outline),
                        ),
                        ButtonSegment(
                          value: TransactionType.income,
                          label: Text('Thu nhập'),
                          icon: Icon(Icons.add_circle_outline),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (Set<TransactionType> newSelection) {
                        setState(() {
                          _type = newSelection.first;
                          _selectedCategory = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Amount Input
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Số tiền',
                prefixText: '₫ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CurrencyInputFormatter(),
                ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập số tiền';
                }
                // Loại bỏ dấu phân cách để kiểm tra số hợp lệ
                final cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
                if (double.tryParse(cleanValue) == null || double.parse(cleanValue) <= 0) {
                  return 'Số tiền phải lớn hơn 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category Selector
            categoriesAsync.when(
              data: (categories) {
                // Set initial category when editing or adding new
                if (_selectedCategory == null && categories.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      // If editing, find the category from transaction
                      if (widget.transaction != null) {
                        _selectedCategory = categories.firstWhere(
                          (c) => c.id == widget.transaction!.categoryId,
                          orElse: () => categories.first,
                        );
                      } else {
                        _selectedCategory = categories.first;
                      }
                    });
                  });
                }
                
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Danh mục', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: categories.map((category) {
                            final isSelected = _selectedCategory?.id == category.id;
                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(category.getIcon(), size: 18),
                                  const SizedBox(width: 4),
                                  Text(category.name),
                                ],
                              ),
                              selected: isSelected,
                              selectedColor: category.getColor(),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = category;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text('Lỗi: $error'),
            ),
            const SizedBox(height: 16),

            // Date Picker
            ListTile(
              title: const Text('Ngày giao dịch'),
              subtitle: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDate,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            const SizedBox(height: 16),

            // Note Input
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Ghi chú (tùy chọn)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save Button
            FilledButton(
              onPressed: () async => await _saveTransaction(),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: Text(
                widget.transaction == null ? 'Thêm giao dịch' : 'Cập nhật',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTransaction() async {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      // Loại bỏ tất cả ký tự không phải số (dấu chấm, dấu phẩy) trước khi parse
      final cleanAmount = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
      final amount = double.tryParse(cleanAmount) ?? 0.0;

      final transaction = Transaction(
        id: widget.transaction?.id ?? const Uuid().v4(),
        amount: amount,
        categoryId: _selectedCategory!.id,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        date: _selectedDate,
        type: _type,
      );

      // Chỉ kiểm tra budget nếu là chi tiêu (expense) và thêm mới
      if (_type == TransactionType.expense && widget.transaction == null) {
        // Kiểm tra xem có budget cho danh mục này không
        final budgetRepository = ref.read(budgetRepositoryProvider);
        final budget = await budgetRepository.getBudgetByCategoryAndMonth(
          _selectedCategory!.id,
          _selectedDate.month,
          _selectedDate.year,
        );

        if (budget == null) {
          // Không có budget - gợi ý tạo
          _showCreateBudgetSuggestion(transaction);
          return;
        } else {
          // Có budget - kiểm tra xem sẽ vượt bao nhiêu
          final transactionRepository = ref.read(transactionRepositoryProvider);
          final currentSpent = await transactionRepository.getExpenseByCategoryAndMonth(
            _selectedCategory!.id,
            _selectedDate.month,
            _selectedDate.year,
          );

          final totalAfterAdd = currentSpent + amount;
          final percentage = (totalAfterAdd / budget.amount) * 100;
          final remaining = budget.amount - totalAfterAdd;

          if (percentage > 100) {
            // Vượt ngân sách - confirm
            _showBudgetExceededConfirm(transaction, remaining.abs());
            return;
          } else if (percentage > 80) {
            // Cảnh báo rõ
            _showBudgetWarning(transaction, percentage, remaining);
            return;
          } else if (percentage > 50) {
            // Cảnh báo nhẹ
            _showBudgetAlert(transaction, percentage, remaining);
            return;
          }
        }
      }

      // Lưu giao dịch
      final isNew = widget.transaction == null;
      if (isNew) {
        ref.read(transactionNotifierProvider.notifier).addTransaction(transaction);
      } else {
        ref.read(transactionNotifierProvider.notifier).updateTransaction(transaction);
      }

      if (mounted) {
        Navigator.pop(context, isNew ? 'Đã thêm giao dịch' : 'Đã cập nhật giao dịch');
      }
    }
  }

  void _showCreateBudgetSuggestion(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.account_balance_wallet, color: Colors.blue, size: 48),
        title: const Text('Chưa có ngân sách'),
        content: Text(
          'Danh mục "${_selectedCategory!.name}" chưa có ngân sách cho tháng này.\n\nBạn có muốn tạo ngân sách không?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndReturn(transaction);
            },
            child: const Text('Bỏ qua'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndReturn(transaction);
              // Mở màn hình tạo ngân sách
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddBudgetScreen(date: _selectedDate),
                ),
              );
            },
            child: const Text('Tạo ngân sách'),
          ),
        ],
      ),
    );
  }

  void _showBudgetAlert(Transaction transaction, double percentage, double remaining) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.info_outline, color: Colors.blue, size: 48),
        title: const Text('Chi tiêu nhiều'),
        content: Text(
          'Giao dịch này sẽ sử dụng ${percentage.toStringAsFixed(1)}% ngân sách.\n'
          'Còn lại: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(remaining)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndReturn(transaction);
            },
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
  }

  void _showBudgetWarning(Transaction transaction, double percentage, double remaining) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning, color: Colors.orange, size: 48),
        title: const Text('Cảnh báo ngân sách'),
        content: Text(
          'Giao dịch này sẽ sử dụng ${percentage.toStringAsFixed(1)}% ngân sách.\n'
          'Còn lại: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(remaining)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndReturn(transaction);
            },
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
  }

  void _showBudgetExceededConfirm(Transaction transaction, double exceededAmount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error_outline, color: Colors.red, size: 48),
        title: const Text('Vượt ngân sách'),
        content: Text(
          'Giao dịch này sẽ làm vượt ngân sách ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(exceededAmount)}\n\n'
          'Bạn có muốn tiếp tục không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _saveAndReturn(transaction);
            },
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAndReturn(Transaction transaction) async {
    try {
      final isNew = widget.transaction == null;
      if (isNew) {
        await ref.read(transactionNotifierProvider.notifier).addTransaction(transaction);
      } else {
        await ref.read(transactionNotifierProvider.notifier).updateTransaction(transaction);
      }

      if (mounted) {
        Navigator.pop(context, isNew ? 'Đã thêm giao dịch' : 'Đã cập nhật giao dịch');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }
}
