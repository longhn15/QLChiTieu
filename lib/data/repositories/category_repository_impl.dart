import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';
import '../../domain/entities/category.dart' as domain;
import '../../domain/repositories/category_repository.dart';
import '../database/database.dart';
import '../mapper/mappers.dart';

/// Implementation of CategoryRepository using Drift
class CategoryRepositoryImpl implements CategoryRepository {
  final AppDatabase _db;

  CategoryRepositoryImpl(this._db);

  // ---------------------------------------------------------------------------
  // CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  @override
  Future<List<domain.Category>> getAllCategories() async {
    final query = _db.select(_db.categories);
    
    // Sắp xếp theo tên (A-Z)
    query.orderBy([(c) => drift.OrderingTerm.asc(c.name)]);
    
    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<List<domain.Category>> getCategoriesByType(bool isIncome) async {
    final query = _db.select(_db.categories)
      ..where((c) => c.isIncome.equals(isIncome))
      ..orderBy([(c) => drift.OrderingTerm.asc(c.name)]);

    final result = await query.get();
    return result.map((data) => data.toEntity()).toList();
  }

  @override
  Future<domain.Category> getCategoryById(String id) async {
    final query = _db.select(_db.categories)
      ..where((c) => c.id.equals(id));

    final result = await query.getSingle();
    return result.toEntity();
  }
  
  @override
  Future<bool> existsByName(String name, bool isIncome) async {
    final normalized = name.trim();
    final query = _db.select(_db.categories)
      ..where((c) => c.isIncome.equals(isIncome))
      ..where((c) => c.name.equals(normalized));

    final result = await query.getSingleOrNull();
    return result != null;
  }

  @override
  Future<void> createCategory(String name, int iconCodePoint, int colorValue, bool isIncome) async {
    // Tự sinh UUID nếu Interface Repository yêu cầu truyền tham số rời rạc
    const uuid = Uuid();
    
    await _db.into(_db.categories).insert(CategoriesCompanion.insert(
      id: drift.Value(uuid.v4()), 
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      isIncome: isIncome,
    ));
  }

  @override
  Future<void> updateCategory(String id, String name, int iconCodePoint, int colorValue, bool isIncome) async {
    // Tạo object Data Class để update (Replace)
    final data = CategoryTableData(
      id: id,
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      isIncome: isIncome,
    );

    // Tìm dòng có id tương ứng và thay thế toàn bộ nội dung
    await _db.update(_db.categories).replace(data);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await (_db.delete(_db.categories)
      ..where((c) => c.id.equals(id)))
      .go();
  }
}