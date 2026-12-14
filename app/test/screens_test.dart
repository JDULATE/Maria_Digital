import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/main.dart';

import 'fake_location.dart';

void main() {
  testWidgets('historial vacío para invitado', (t) async {
    await t
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));
    await t.tap(find.byIcon(Icons.history));
    await t.pumpAndSettle();
    expect(find.text('Aún no hay viajes completados.'), findsOneWidget);
  });

  testWidgets('viaje completado aparece en historial con recibo', (t) async {
    await t
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));
    await t.tap(find.text('Iniciar viaje'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    await t.tap(find.text('Finalizar viaje'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    await t.tap(find.byIcon(Icons.history));
    await t.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    await t.tap(find.byType(ListTile));
    await t.pumpAndSettle();
    expect(find.textContaining('PROTOTIPO / INFORMATIVO'), findsOneWidget);
  });

  testWidgets('comparación clasifica y nunca acusa', (t) async {
    await t
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));
    await t.tap(
        find.text('Comparar con otro recibo (datos introducidos manualmente)'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(0), '5000');
    await t.enterText(find.byType(TextField).at(1), '5800');
    await t.tap(find.text('Comparar'));
    await t.pumpAndSettle();
    expect(find.textContaining('Estado:'), findsOneWidget);
    expect(find.textContaining('no es prueba de fraude'), findsWidgets);
  });

  testWidgets('perfil: guardar y volver a invitado', (t) async {
    await t
        .pumpWidget(MariaDigitalApp(locationProvider: FakeLocationProvider()));
    await t.tap(find.byIcon(Icons.person_outline));
    await t.pumpAndSettle();
    await t.tap(find.text('Guardar perfil'));
    await t.pumpAndSettle();
    expect(find.text('María Digital'), findsOneWidget);
  });
}
