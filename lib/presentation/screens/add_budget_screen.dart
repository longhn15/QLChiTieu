import 'package:expensetracker/presentation/screens/CurrencyInputFormatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/category.dart';
import '../notifiers/budget_notifier.dart';
import '../notifiers/category_notifier.dart';
import 'package:intl/intl.dart';

/// Screen for adding or editing a budget
class AddBudgetScreen extends ConsumerStatefulWidget {
  final DateTime date;
  final Budget? budget;

  const AddBudgetScreen({super.key, required this.date, this.budget});

  @override
  ConsumerState<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends ConsumerState<AddBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  
  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      double soTienCanSua = widget.budget!.amount;
      if (soTienCanSua > 0) {
        // 1. Tạo định dạng giống hệt trong InputFormatter
        final formatter = NumberFormat('#,###', 'vi_VN');
        
        // 2. Format số thành chuỗi (1000000 -> "1,000,000")
        // Lưu ý: ép kiểu về int nếu bạn không muốn hiện số thập phân .0
        String formattedString = formatter.format(soTienCanSua.toInt());
        
        // 3. Gán vào controller
        _amountController.text = formattedString;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'Thêm ngân sách' : 'Sửa ngân sách'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Month/Year display
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Tháng áp dụng'),
                subtitle: Text('Tháng ${widget.date.month}/${widget.date.year}'),
              ),
            ),
            const SizedBox(height: 16),

            // Amount Input
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Số tiền ngân sách',
                prefixText: '₫ ',
                border: OutlineInputBorder(),
                helperText: 'Nhập hạn mức chi tiêu cho danh mục này',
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
            const SizedBox(height: 24),

            // Category Selector
            categoriesAsync.when(
              data: (categories) {
                // Set initial category if editing
                if (widget.budget != null && _selectedCategory == null) {
                  _selectedCategory = categories.firstWhere(
                    (c) => c.id == widget.budget!.categoryId,
                    orElse: () => categories.first,
                  );
                } else if (_selectedCategory == null && categories.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _selectedCategory = categories.first;
                    });
                  });
                }
                
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Danh mục chi tiêu',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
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
                              selectedColor: category.getColor().withOpacity(0.3),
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
            const SizedBox(height: 24),

            // Info card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Bạn sẽ nhận được cảnh báo khi chi tiêu vượt quá 70% ngân sách',
                        style: TextStyle(color: Colors.blue[700], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            FilledButton(
              onPressed: _saveBudget,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: Text(
                widget.budget == null ? 'Thêm ngân sách' : 'Cập nhật',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBudget() async {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      // Loại bỏ tất cả ký tự không phải số (dấu chấm, dấu phẩy) trước khi parse
      final cleanAmount = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
      final amount = double.tryParse(cleanAmount) ?? 0.0;

      final budget = Budget(
        id: widget.budget?.id ?? const Uuid().v4(),
        categoryId: _selectedCategory!.id,
        amount: amount,
        month: widget.date.month,
        year: widget.date.year,
      );

      // Persist then refresh progress provider so list updates immediately on return.
      if (widget.budget == null) {
        final merged = await ref.read(budgetNotifierProvider.notifier).addBudget(budget);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(merged
                  ? 'Đã cộng thêm vào ngân sách hiện có'
                  : 'Đã thêm ngân sách mới'),
            ),
          );
        }
      } else {
        await ref.read(budgetNotifierProvider.notifier).updateBudget(budget);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã cập nhật ngân sách')),
          );
        }
      }

      ref.invalidate(budgetProgressProvider(widget.date));

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
