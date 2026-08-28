import 'package:debt_manager/data/datasources/local/database_helper.dart';
import 'package:debt_manager/data/models/invoice_model.dart';
import 'package:debt_manager/domain/entities/invoice.dart';
import 'package:debt_manager/domain/repositories/invoice_repository.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;

  @override
  Future<int> createInvoice(Invoice invoice) async {
    final db = await dbHelper.database;
    
    return await db.transaction((txn) async {
      // 1. Insert Invoice
      final invoiceModel = InvoiceModel(
        customerId: invoice.customerId,
        holderName: invoice.holderName,
        totalAmount: invoice.totalAmount,
        date: invoice.date,
        isDebt: invoice.isDebt,
        notes: invoice.notes,
      );
      final invoiceId = await txn.insert('invoices', invoiceModel.toJson());

      // 2. Insert Items and update stock
      for (var item in invoice.items) {
        final itemModel = InvoiceItemModel(
          invoiceId: invoiceId,
          productId: item.productId,
          customProductName: item.customProductName,
          quantity: item.quantity,
          price: item.price,
        );
        await txn.insert('invoice_items', itemModel.toJson());

        // Update product stock only if it's a registered product
        if (item.productId != null) {
          await txn.rawUpdate(
            'UPDATE products SET stock = stock - ? WHERE id = ?',
            [item.quantity, item.productId],
          );
        }
      }

      // 3. Update customer debt if applicable
      if (invoice.isDebt && invoice.customerId != null) {
        await txn.rawUpdate(
          'UPDATE customers SET total_debt = total_debt + ? WHERE id = ?',
          [invoice.totalAmount, invoice.customerId],
        );
      }

      return invoiceId;
    });
  }

  @override
  Future<List<Invoice>> getInvoices() async {
    final db = await dbHelper.database;
    final result = await db.query('invoices', orderBy: 'date DESC');
    return result.map((json) => InvoiceModel.fromJson(json)).toList();
  }

  @override
  Future<List<Invoice>> getCustomerInvoices(int customerId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'invoices',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'date DESC',
    );
    return result.map((json) => InvoiceModel.fromJson(json)).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getCustomerStatement(int customerId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT i.id as invoice_id, i.date, i.notes, COALESCE(p.name, ii.custom_product_name) as product_name, ii.price, ii.quantity, (ii.price * ii.quantity) as total
      FROM invoices i
      JOIN invoice_items ii ON i.id = ii.invoice_id
      LEFT JOIN products p ON ii.product_id = p.id
      WHERE i.customer_id = ? AND i.is_debt = 1
      ORDER BY i.date DESC
    ''', [customerId]);
    return result;
  }

  @override
  Future<List<Map<String, dynamic>>> getInvoiceDetails(int invoiceId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(p.name, ii.custom_product_name) as product_name, ii.price, ii.quantity, (ii.price * ii.quantity) as total
      FROM invoice_items ii
      LEFT JOIN products p ON ii.product_id = p.id
      WHERE ii.invoice_id = ?
    ''', [invoiceId]);
    return result;
  }
}
