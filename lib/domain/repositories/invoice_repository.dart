import 'package:debt_manager/domain/entities/invoice.dart';

abstract class InvoiceRepository {
  Future<int> createInvoice(Invoice invoice);
  Future<List<Invoice>> getInvoices();
  Future<List<Invoice>> getCustomerInvoices(int customerId);
  Future<List<Map<String, dynamic>>> getCustomerStatement(int customerId);
  Future<List<Map<String, dynamic>>> getInvoiceDetails(int invoiceId);
}
