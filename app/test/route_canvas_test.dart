import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/route_canvas.dart';
import 'package:trace_engine/trace_engine.dart';

void main() {
  testWidgets('lienzo vacío muestra texto y no falla', (t) async {
    await t.pumpWidget(const MaterialApp(
        home:
            SizedBox(width: 300, height: 200, child: RouteCanvas(points: []))));
    expect(find.textContaining('aparecerá aquí'), findsOneWidget);
  });

  testWidgets('viaje largo (5000 puntos) se dibuja sin excepción', (t) async {
    final pts = List.generate(
      5000,
      (i) => TracePoint(
          latitude: 9.93 + i * 0.00001,
          longitude: -84.08 + (i % 7) * 0.00001,
          providerTimeMs: i * 1000),
    );
    await t.pumpWidget(MaterialApp(
        home: SizedBox(
            width: 300, height: 200, child: RouteCanvas(points: pts))));
    expect(find.byType(CustomPaint), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('un solo punto y puntos rechazados no fallan', (t) async {
    final pts = [
      const TracePoint(latitude: 9.93, longitude: -84.08, providerTimeMs: 1),
      const TracePoint(
          latitude: 9.94,
          longitude: -84.08,
          accepted: false,
          providerTimeMs: 2),
    ];
    await t.pumpWidget(MaterialApp(
        home: SizedBox(
            width: 300, height: 200, child: RouteCanvas(points: pts))));
    expect(t.takeException(), isNull);
  });
}
