class Product {
  final int? id;
  final String name;
  final String? barcode;
  final double price;
  final int stock;

  Product({
    this.id,
    required this.name,
    this.barcode,
    required this.price,
    required this.stock,
  });
}
