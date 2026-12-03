import 'package:flutter_test/flutter_test.dart';
import 'package:mi_stock/data/catalog.dart';
import 'package:mi_stock/core/quantity.dart';
void main() {
  test('Catálogo inicial de 34 productos sin duplicados', () {
    expect(initialCatalog.length, 34);
    expect(initialCatalog.map((p) => catalogKey(p.name)).toSet().length, 34);
    expect(initialSuppliers.map((s) => initialCatalog.where((p) => p.supplier == s).length).toList(), [13,7,7,7]);
    for (final p in initialCatalog) {
      expect(categories, contains(p.category));
      expect(units, contains(p.unit));
    }
    expect(initialCatalog.singleWhere((p) => p.name == 'Salchichas (5 unidades)').unit, 'unidad');
  });
  test('Comparación de nombres sin acentos ni mayúsculas', () {
    expect(catalogKey('  JAMÓN  Pierna '), catalogKey('Jamon pierna'));
  });
}
