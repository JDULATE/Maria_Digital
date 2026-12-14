import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/main.dart';

import 'fake_location.dart';
import 'package:trip_domain/trip_domain.dart';

void main() {
  testWidgets('el invitado inicia sin cuenta y el estado inicial es inactivo',
      (WidgetTester tester) async {
    await tester
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));

    // Pantalla principal visible
    expect(find.text('María Digital'), findsOneWidget);
    expect(find.text(TripState.inactive.label), findsOneWidget);

    // Etiqueta de prototipo/informativo presente
    expect(find.textContaining('PROTOTIPO / INFORMATIVO'), findsOneWidget);

    // Botón de Iniciar viaje visible
    expect(find.text('Iniciar viaje'), findsOneWidget);

    // Importe inicial cero (banderazo aplicado solo tras iniciar)
    expect(find.text('₡0.00'), findsOneWidget);
  });

  testWidgets(
      'iniciar y finalizar viaje transiciona por estados inactivo/activo/completado',
      (WidgetTester tester) async {
    await tester
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));

    expect(find.text(TripState.inactive.label), findsOneWidget);
    expect(find.text(TripState.active.label), findsNothing);

    // Iniciar viaje (aplica banderazo)
    await tester.tap(find.text('Iniciar viaje'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text(TripState.active.label), findsOneWidget);
    expect(find.text('Finalizar viaje'), findsOneWidget);
    // Banderazo aplicado: ₡870 para regular sedán
    expect(find.text('₡870.00'), findsOneWidget);

    // Finalizar viaje
    await tester.tap(find.text('Finalizar viaje'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text(TripState.completed.label), findsOneWidget);
  });

  testWidgets('puede navegar a pantalla de perfil local opcional',
      (WidgetTester tester) async {
    await tester
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Perfil del conductor (local, opcional)'), findsOneWidget);
    expect(find.textContaining('El uso invitado está activo por defecto'),
        findsOneWidget);
  });

  testWidgets('puede navegar a pantalla de comparación manual',
      (WidgetTester tester) async {
    await tester
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));

    await tester.tap(
        find.text('Comparar con otro recibo (datos introducidos manualmente)'));
    await tester.pumpAndSettle();

    expect(find.text('Comparar dos mediciones'), findsOneWidget);
    expect(find.textContaining('Una discrepancia no es prueba de fraude'),
        findsOneWidget);
  });
}
