import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Frases de bienvenida personalizadas para Mariana.
const welcomeMessages = <String>[
  'Que tenga un buen día mi vida preciosa',
  'Que hoy tengas un día tan bonito como tu sonrisa.',
  'Que tengas una mañana llena de alegría, preciosa.',
  'Mariana, que hoy todo te salga de maravilla.',
  'Que nunca te falten motivos para sonreír.',
  'Que tengas un día lleno de buenas noticias y momentos bonitos.',
  'Que hoy la vida te regale muchas alegrías.',
  'Mucho éxito en tu día, preciosa. ¡Tú puedes!',
  'Que tengas un día tranquilo, bonito y lleno de cariño.',
  'Que hoy cada pequeño logro te haga sonreír.',
  'Que tengas un día maravilloso, Mariana.',
  'Que hoy encuentres alegría hasta en las cosas más pequeñas.',
  'Que tu día esté lleno de luz y cosas bonitas.',
  'Que hoy todo vaya bien y tengas tiempo para disfrutar.',
  'Que tengas una jornada hermosa y llena de buenas energías.',
  'Que esta sea una de esas mañanas que empiezan con una sonrisa.',
  'Mariana, mereces un día lleno de paz y alegrías.',
  'Que hoy recibas todo el cariño y la alegría que mereces.',
  'Que tengas un día bonito y recuerdes lo mucho que vales.',
  'Que hoy sea un gran día, preciosa. ¡Mucho ánimo!',
];

int nextWelcomeIndex(int current) => (current + 1) % welcomeMessages.length;

// Preferencia independiente: no cambia el esquema ni los datos del inventario.
// Guarda el siguiente índice para recorrer las 20 frases sin repetirlas.
int _fallbackIndex = 0;
Future<String> nextWelcomeMessage() async {
  var index = _fallbackIndex;
  try {
    final directory = Directory(await getDatabasesPath());
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, 'mi_stock_welcome_index.txt'));
    if (await file.exists()) {
      final saved = int.tryParse((await file.readAsString()).trim());
      if (saved != null && saved >= 0 && saved < welcomeMessages.length) {
        index = saved;
      }
    }
    final next = nextWelcomeIndex(index);
    _fallbackIndex = next;
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString('$next', flush: true);
    await temporary.rename(file.path);
  } catch (_) {
    // Una falla al guardar la preferencia no impide usar la app.
    _fallbackIndex = nextWelcomeIndex(index);
  }
  return welcomeMessages[index];
}
