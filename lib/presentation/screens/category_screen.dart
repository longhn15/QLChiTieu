import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../notifiers/category_notifier.dart';
import 'add_category_screen.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Danh mục'),
        elevation: 0,
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có danh mục nào',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nhấn nút + để tạo danh mục mới',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          // Chia categories theo loại
          final expenseCategories = categories.where((c) => !c.isIncome).toList();
          final incomeCategories = categories.where((c) => c.isIncome).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (expenseCategories.isNotEmpty) ...[
                _buildSectionHeader('Chi tiêu', Colors.red),
                const SizedBox(height: 12),
                ...expenseCategories.map((category) => 
                  _buildCategoryTile(context, ref, category)
                ),
                const SizedBox(height: 24),
              ],
              if (incomeCategories.isNotEmpty) ...[
                _buildSectionHeader('Thu nhập', Colors.green),
                const SizedBox(height: 12),
                ...incomeCategories.map((category) => 
                  _buildCategoryTile(context, ref, category)
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Lỗi: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddCategoryScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(BuildContext context, WidgetRef ref, Category category) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: category.getColor().withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            category.getIcon(),
            color: category.getColor(),
            size: 28,
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          category.isIncome ? 'Thu nhập' : 'Chi tiêu',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddCategoryScreen(category: category),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final canDelete = await ref
                    .read(categoryNotifierProvider.notifier)
                    .canDeleteCategory(category.id);

                if (context.mounted) {
                  _showDeleteDialog(context, ref, category, canDelete);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    Category category,
    bool canDelete,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa danh mục'),
        content: Text(
          canDelete
              ? 'Bạn có chắc muốn xóa danh mục "${category.name}"?'
              : 'Danh mục "${category.name}" đang được sử dụng trong giao dịch. Vui lòng xóa các giao dịch liên quan trước.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: canDelete
                ? () async {
                    final msg = await ref
                        .read(categoryNotifierProvider.notifier)
                        .deleteCategory(category.id);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                : null,
            style: TextButton.styleFrom(
              foregroundColor: canDelete ? Colors.red : Colors.grey,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
