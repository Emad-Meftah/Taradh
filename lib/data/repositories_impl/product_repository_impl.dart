import 'package:debt_manager/data/datasources/local/database_helper.dart';
import 'package:debt_manager/data/models/product_model.dart';
import 'package:debt_manager/domain/entities/product.dart';
import 'package:debt_manager/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;

  @override
  Future<List<Product>> getProducts() async {
    final db = await dbHelper.database;
    final result = await db.query('products');
    return result.map((json) => ProductModel.fromJson(json)).toList();
  }

  @override
  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
    );
    if (result.isNotEmpty) {
      return ProductModel.fromJson(result.first);
    }
    return null;
  }

  @override
  Future<int> addProduct(Product product) async {
    final db = await dbHelper.database;
    final model = ProductModel(
      id: product.id,
      name: product.name,
      barcode: product.barcode,
      price: product.price,
      stock: product.stock,
    );
    return await db.insert('products', model.toJson());
  }

  @override
  Future<int> updateProduct(Product product) async {
    final db = await dbHelper.database;
    final model = ProductModel(
      id: product.id,
      name: product.name,
      barcode: product.barcode,
      price: product.price,
      stock: product.stock,
    );
    return await db.update(
      'products',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  @override
  Future<int> deleteProduct(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
