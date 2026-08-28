class Customer {
  final int? id;
  final String name;
  final String? phone;
  final double totalDebt;

  Customer({
    this.id,
    required this.name,
    this.phone,
    this.totalDebt = 0.0,
  });
}
