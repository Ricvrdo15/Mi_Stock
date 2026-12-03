// Milésimas de cada unidad: evita errores de punto flotante.
const categories = ['Fiambres', 'Quesos', 'Embutidos', 'Otros'];
const units = ['kg', 'unidad'];
const maxQuantity = 999999999999;

bool authorized(String value) => value.toLowerCase() == 'mariana';

int? parseQuantity(String input) {
  final value = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null || whole > maxQuantity ~/ 1000) return null;
  final fraction = parts.length == 2 ? int.parse(parts[1].padRight(3, '0')) : 0;
  final result = whole * 1000 + fraction;
  return result <= maxQuantity ? result : null;
}

String quantity(int value) {
  final sign = value < 0 ? '-' : '';
  final absolute = value.abs();
  final fraction = (absolute % 1000).toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$sign${absolute ~/ 1000}${fraction.isEmpty ? '' : ',$fraction'}';
}
String dateLabel(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
String timeLabel(DateTime date) => '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
