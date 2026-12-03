class Product {
  final int id, stock, minimum;
  final String name, category, unit, notes, supplier;
  const Product({required this.id, required this.name, required this.category, required this.stock, required this.minimum, required this.unit, required this.notes, this.supplier = 'Sin proveedor'});
  bool get low => stock <= minimum;
  factory Product.fromMap(Map<String, Object?> m) => Product(id: m['id'] as int, name: m['name'] as String, category: m['category'] as String, stock: m['stock'] as int, minimum: m['minimum'] as int, unit: m['unit'] as String, notes: m['notes'] as String, supplier: m['supplier'] as String? ?? 'Sin proveedor');
}

class Movement {
  final String name, unit, type, supplier;
  final int amount, resulting;
  final DateTime date;
  const Movement({required this.name, required this.unit, required this.type, required this.amount, required this.resulting, required this.date, this.supplier = 'Sin proveedor'});
  bool get incoming => type == 'entrada';
  factory Movement.fromMap(Map<String, Object?> m) => Movement(name: m['product_name'] as String, supplier: m['supplier'] as String? ?? 'Sin proveedor', unit: m['unit'] as String, type: m['type'] as String, amount: m['amount'] as int, resulting: m['resulting'] as int, date: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int));
}
