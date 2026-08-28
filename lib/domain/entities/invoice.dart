import 'package:debt_manager/domain/entities/product.dart';

class InvoiceItem {
  final int? id;
  final int? invoiceId;
  final int? productId;
  final String? customProductName;
  final int quantity;
  final double price;
  
  Product? product;

  InvoiceItem({
    this.id,
    this.invoiceId,
    this.productId,
    this.customProductName,
    required this.quantity,
    required this.price,
    this.product,
  });
}

class Invoice {
  final int? id;
  final int? customerId;
  final double totalAmount;
  final DateTime date;
  final bool isDebt;
  final String? notes;
  final String? holderName;
  final List<InvoiceItem> items;

  Invoice({
    this.id,
    this.customerId,
    this.holderName,
    required this.totalAmount,
    required this.date,
    required this.isDebt,
    this.notes,
    this.items = const [],
  });
}
