import 'package:debt_manager/domain/entities/invoice.dart';

class InvoiceItemModel extends InvoiceItem {
  InvoiceItemModel({
    super.id,
    super.invoiceId,
    super.productId,
    super.customProductName,
    required super.quantity,
    required super.price,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'],
      invoiceId: json['invoice_id'],
      productId: json['product_id'],
      customProductName: json['custom_product_name'],
      quantity: json['quantity'] ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'invoice_id': invoiceId,
      'product_id': productId,
      'custom_product_name': customProductName,
      'quantity': quantity,
      'price': price,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}

class InvoiceModel extends Invoice {
  InvoiceModel({
    super.id,
    super.customerId,
    super.holderName,
    required super.totalAmount,
    required super.date,
    required super.isDebt,
    super.notes,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'],
      customerId: json['customer_id'],
      holderName: json['holder_name'],
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      isDebt: json['is_debt'] == 1,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'customer_id': customerId,
      'holder_name': holderName,
      'total_amount': totalAmount,
      'date': date.toIso8601String(),
      'is_debt': isDebt ? 1 : 0,
      'notes': notes,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}
