import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/main.dart';

void main() {
  testWidgets('el invitado inicia sin cuenta y el estado inicial es inactivo',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MariaDigitalApp());

    // Pantalla principal visible
    expect(find.text('María Digital'), findsOneWidget);
    expect(find.text('Inactivo'), findsOneWidget);

    // Etiqueta de prototipo/informativo presente
    expect(find.textContaining('PROTOTIPO / INFORMATIVO'), findsOneWidget);

    // Botón de Iniciar viaje visible
    expect(find.text('Iniciar viaje'), findsOneWidget);

    // Importe inicial cero
    expect(find.text('₡0.00'), findsOneWidget);
  });

  testWidgets('iniciar y finalizar viaje transiciona por estados inactivo/activo/completado',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MariaDigitalApp());

    expect(find.text('Inactivo'), findsOneWidget);
    expect(find.text('Viaje activo'), findsNothing);

    // Iniciar viaje
    await tester.tap(find.text('Iniciar viaje'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Viaje activo'), findsOneWidget);
    expect(find.text('Finalizar viaje'), findsOneWidget);

    // Finalizar viaje
    await tester.tap(find.text('Finalizar viaje'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Viaje completado'), findsOneWidget);
  });

  testWidgets('puede navegar a pantalla de perfil local opcional',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MariaDigitalApp());

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Perfil del conductor (local, opcional)'), findsOneWidget);
    expect(find.textContaining('El uso invitado está activo por defecto'), findsOneWidget);
  });

  testWidgets('puede navegar a pantalla de comparación manual',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MariaDigitalApp());

    await tester.tap(find.text('Comparar con otro recibo (datos introducidos manualmente)'));
    await tester.pumpAndSettle();

    expect(find.text('Comparar dos mediciones'), findsOneWidget);
    expect(find.textContaining('Una discrepancia no es prueba de fraude'), findsOneWidget);
  });
}
