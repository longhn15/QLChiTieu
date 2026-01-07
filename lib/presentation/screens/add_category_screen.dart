import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../notifiers/category_notifier.dart';

class AddCategoryScreen extends ConsumerStatefulWidget {
  final Category? category;

  const AddCategoryScreen({super.key, this.category});

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late bool _isIncome;
  IconData _selectedIcon = Icons.shopping_cart;
  Color _selectedColor = Colors.blue;

  // Danh sách icons phổ biến
  static const List<IconData> _availableIcons = [
    Icons.shopping_cart,
    Icons.restaurant,
    Icons.directions_car,
    Icons.home,
    Icons.phone_android,
    Icons.local_hospital,
    Icons.school,
    Icons.fitness_center,
    Icons.movie,
    Icons.flight,
    Icons.hotel,
    Icons.shopping_bag,
    Icons.coffee,
    Icons.fastfood,
    Icons.local_gas_station,
    Icons.train,
    Icons.pets,
    Icons.child_care,
    Icons.theater_comedy,
    Icons.sports_soccer,
    Icons.music_note,
    Icons.business,
    Icons.work,
    Icons.attach_money,
    Icons.card_giftcard,
    Icons.savings,
    Icons.account_balance_wallet,
  ];

  // Màu sắc phổ biến
  static const List<Color> _availableColors = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _isIncome = widget.category?.isIncome ?? false;
    
    if (widget.category != null) {
      _selectedIcon = widget.category!.getIcon();
      _selectedColor = widget.category!.getColor();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Sửa danh mục' : 'Thêm danh mục'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Preview
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _selectedColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  _selectedIcon,
                  size: 50,
                  color: _selectedColor,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Tên danh mục
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên danh mục',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên danh mục';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Loại (Thu nhập/Chi tiêu)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Loại',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.arrow_downward, size: 18),
                                SizedBox(width: 8),
                                Text('Chi tiêu'),
                              ],
                            ),
                            selected: !_isIncome,
                            onSelected: (selected) {
                              setState(() => _isIncome = false);
                            },
                            selectedColor: Colors.red[100],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.arrow_upward, size: 18),
                                SizedBox(width: 8),
                                Text('Thu nhập'),
                              ],
                            ),
                            selected: _isIncome,
                            onSelected: (selected) {
                              setState(() => _isIncome = true);
                            },
                            selectedColor: Colors.green[100],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Chọn icon
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chọn biểu tượng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableIcons.map((icon) {
                        final isSelected = icon == _selectedIcon;
                        return InkWell(
                          onTap: () => setState(() => _selectedIcon = icon),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? _selectedColor.withOpacity(0.2)
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? _selectedColor : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              icon,
                              color: isSelected ? _selectedColor : Colors.grey[600],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Chọn màu
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chọn màu sắc',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableColors.map((color) {
                        final isSelected = color == _selectedColor;
                        return InkWell(
                          onTap: () => setState(() => _selectedColor = color),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? Colors.black : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nút lưu
            ElevatedButton(
              onPressed: _saveCategory,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isEditing ? 'Cập nhật' : 'Thêm danh mục',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final iconCodePoint = _selectedIcon.codePoint;
    final colorValue = _selectedColor.value;

    print('Saving category: $name, icon: $iconCodePoint, color: $colorValue');

    try {
      if (widget.category != null) {
        // Cập nhật
        print('Updating existing category');
        final msg = await ref.read(categoryNotifierProvider.notifier).updateCategory(
          widget.category!.id,
          name,
          iconCodePoint,
          colorValue,
          _isIncome,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      } else {
        // Thêm mới
        print('Adding new category');
        final msg = await ref.read(categoryNotifierProvider.notifier).addCategory(
          name,
          iconCodePoint,
          colorValue,
          _isIncome,
        );
        print('Category added successfully');
        
        // Invalidate các FutureProvider để refresh danh sách category
        ref.invalidate(expenseCategoriesProvider);
        ref.invalidate(incomeCategoriesProvider);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      }
      if (mounted) {
        print('Closing add category screen');
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error saving category: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }
}
