import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../core/quantity.dart';
import '../models/inventory.dart';
import 'catalog.dart';

class InventoryDb {
  InventoryDb._();
  static final instance = InventoryDb._();
  Future<Database>? _opening;
  Future<Database> get db => _opening ??= _open();

  Future<Database> _open() async {
    try {
      return await openDatabase(p.join(await getDatabasesPath(), 'mi_stock.db'), version: 2,
        onConfigure: (db) async { await db.execute('PRAGMA foreign_keys = ON'); },
        onCreate: (db, version) async {
          await db.execute('''CREATE TABLE products (
            id INTEGER PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
            stock INTEGER NOT NULL CHECK(stock >= 0), minimum INTEGER NOT NULL CHECK(minimum >= 0),
            unit TEXT NOT NULL CHECK(unit IN ('kg','unidad')), notes TEXT NOT NULL DEFAULT '', supplier TEXT NOT NULL DEFAULT 'Sin proveedor'
          )''');
          await db.execute('''CREATE TABLE movements (
            id INTEGER PRIMARY KEY, product_id INTEGER NOT NULL REFERENCES products(id),
            product_name TEXT NOT NULL, unit TEXT NOT NULL, supplier TEXT NOT NULL DEFAULT 'Sin proveedor',
            type TEXT NOT NULL CHECK(type IN ('entrada','salida')),
            amount INTEGER NOT NULL CHECK(amount > 0), previous INTEGER NOT NULL CHECK(previous >= 0),
            resulting INTEGER NOT NULL CHECK(resulting >= 0), created_at INTEGER NOT NULL
          )''');
          await db.execute('CREATE INDEX movements_date ON movements(created_at, id)');
          await db.execute('CREATE INDEX movements_product ON movements(product_id)');
          await _seedCatalog(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute("ALTER TABLE products ADD COLUMN supplier TEXT NOT NULL DEFAULT 'Sin proveedor'");
            await db.execute("ALTER TABLE movements ADD COLUMN supplier TEXT NOT NULL DEFAULT 'Sin proveedor'");
            await _seedCatalog(db);
          }
        });
    } catch (_) { _opening = null; rethrow; }
  }

  // Ejecutado solo durante creación o migración de SQLite. No reinicia stock.
  Future<void> _seedCatalog(DatabaseExecutor db) async {
    final existing = await db.query('products');
    for (final item in initialCatalog) {
      final matches = existing.where((row) => catalogKey(row['name'] as String) == catalogKey(item.name));
      if (matches.isEmpty) {
        await db.insert('products', {'name':item.name, 'category':item.category,
          'supplier':item.supplier, 'unit':item.unit, 'stock':0, 'minimum':0, 'notes':''});
      } else if (matches.length == 1 && matches.single['supplier'] == unassignedSupplier) {
        await db.update('products', {'supplier':item.supplier}, where:'id = ?', whereArgs:[matches.single['id']]);
      }
      // Si hay varios productos previos con el mismo nombre, no adivinar su proveedor.
    }
  }

  Future<bool> canChangeUnit(Product product) async {
    if (product.stock != 0) return false;
    return (await (await db).query('movements', columns:['id'], where:'product_id = ?', whereArgs:[product.id], limit:1)).isEmpty;
  }

  Future<List<Product>> products() async => (await (await db).query('products', orderBy: 'supplier COLLATE NOCASE, name COLLATE NOCASE, id')).map(Product.fromMap).toList();

  Future<void> save({int? id, required String name, required String category, required String unit, required int initial, required int minimum, required String notes, required String supplier}) async {
    if (name.trim().isEmpty || !categories.contains(category) || !units.contains(unit) || initial < 0 || minimum < 0 || initial > maxQuantity || minimum > maxQuantity) {
      throw const FormatException('Revisa los datos del producto.');
    }
    final database = await db;
    await database.transaction((txn) async {
      final data = <String, Object?>{'name':name.trim(), 'category':category, 'minimum':minimum, 'notes':notes.trim(), 'supplier':supplier.trim().isEmpty ? unassignedSupplier : supplier.trim()};
      if (id == null) {
        data.addAll({'unit':unit, 'stock':initial});
        final newId = await txn.insert('products', data);
        if (initial > 0) await _record(txn, newId, name.trim(), unit, data['supplier'] as String, true, initial, 0, initial);
      } else {
        // Permite corregir la unidad solo antes del primer movimiento.
        final rows = await txn.query('products', where:'id = ?', whereArgs:[id], limit:1);
        if (rows.isEmpty) throw const FormatException('El producto no existe.');
        final current = Product.fromMap(rows.single);
        if (current.unit != unit) {
          final moves = await txn.query('movements', columns:['id'], where:'product_id = ?', whereArgs:[id], limit:1);
          if (current.stock != 0 || moves.isNotEmpty) throw const FormatException('No se puede cambiar la unidad de un producto con movimientos.');
          data['unit'] = unit;
        }
        final count = await txn.update('products', data, where: 'id = ?', whereArgs:[id]);
        if (count != 1) throw const FormatException('El producto no existe.');
      }
    });
  }

  Future<void> move(int id, bool incoming, int amount) async {
    if (amount <= 0 || amount > maxQuantity) throw const FormatException('Ingresa una cantidad mayor a cero.');
    final database = await db;
    // Una única transacción: stock e historial se guardan juntos o no se guardan.
    await database.transaction((txn) async {
      final rows = await txn.query('products', where:'id = ?', whereArgs:[id], limit:1);
      if (rows.isEmpty) throw const FormatException('El producto no existe.');
      final product = Product.fromMap(rows.single);
      final next = product.stock + (incoming ? amount : -amount);
      if (next < 0) throw const FormatException('No hay stock suficiente para esta salida.');
      if (next > maxQuantity) throw const FormatException('La cantidad supera el límite permitido.');
      await txn.update('products', {'stock':next}, where:'id = ?', whereArgs:[id]);
      await _record(txn, id, product.name, product.unit, product.supplier, incoming, amount, product.stock, next);
    });
  }

  Future<void> _record(Transaction txn, int id, String name, String unit, String supplier, bool incoming, int amount, int previous, int next) async {
    await txn.insert('movements', {'product_id':id, 'product_name':name, 'unit':unit, 'supplier':supplier, 'type':incoming?'entrada':'salida', 'amount':amount, 'previous':previous, 'resulting':next, 'created_at':DateTime.now().millisecondsSinceEpoch});
  }

  Future<List<Movement>> history(DateTime? day) async {
    // Límites de día local; no sumar 24 horas por cambios de horario.
    final start = day == null ? null : DateTime(day.year, day.month, day.day);
    final end = day == null ? null : DateTime(day.year, day.month, day.day + 1);
    final rows = await (await db).query('movements', where: day == null ? null : 'created_at >= ? AND created_at < ?', whereArgs: day == null ? null : [start!.millisecondsSinceEpoch, end!.millisecondsSinceEpoch], orderBy:'created_at DESC, id DESC');
    return rows.map(Movement.fromMap).toList();
  }
}
