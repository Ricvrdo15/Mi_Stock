import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mi_stock/core/welcome_messages.dart';
import 'package:mi_stock/screens/welcome.dart';

void main() {
  test('20 frases únicas, con la frase solicitada primero y rotación completa', () {
    expect(welcomeMessages.length, 20);
    expect(welcomeMessages.toSet().length, 20);
    expect(welcomeMessages.first, 'Que tenga un buen día mi vida preciosa');
    var index = 0;
    final visited = <int>{};
    for (var i = 0; i < 20; i++) {
      visited.add(index);
      index = nextWelcomeIndex(index);
    }
    expect(visited.length, 20);
    expect(index, 0);
  });

  testWidgets('Cierre automático después de diez segundos', (tester) async {
    var closes = 0;
    await tester.pumpWidget(MaterialApp(home: WelcomeScreen(
      loadMessage: () async => welcomeMessages.first,
      onClose: () => closes++,
    )));
    await tester.pump();
    expect(find.text(welcomeMessages.first), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    expect(closes, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(closes, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('La X cierra de inmediato y cancela el temporizador', (tester) async {
    var closes = 0;
    await tester.pumpWidget(MaterialApp(home: WelcomeScreen(
      loadMessage: () async => welcomeMessages.first,
      onClose: () => closes++,
    )));
    await tester.pump();
    await tester.tap(find.byTooltip('Cerrar bienvenida'));
    expect(closes, 1);
    await tester.pump(const Duration(seconds: 11));
    expect(closes, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
