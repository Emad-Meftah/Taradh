import 'package:debt_manager/data/datasources/local/database_helper.dart';
import 'package:debt_manager/data/models/customer_model.dart';
import 'package:debt_manager/domain/entities/customer.dart';
import 'package:debt_manager/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;

  @override
  Future<List<Customer>> getCustomers() async {
    final db = await dbHelper.database;
    final result = await db.query('customers');
    return result.map((json) => CustomerModel.fromJson(json)).toList();
  }

  @override
  Future<int> addCustomer(Customer customer) async {
    final db = await dbHelper.database;
    final model = CustomerModel(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      totalDebt: customer.totalDebt,
    );
    return await db.insert('customers', model.toJson());
  }

  @override
  Future<int> updateCustomer(Customer customer) async {
    final db = await dbHelper.database;
    final model = CustomerModel(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      totalDebt: customer.totalDebt,
    );
    return await db.update(
      'customers',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  @override
  Future<int> deleteCustomer(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
