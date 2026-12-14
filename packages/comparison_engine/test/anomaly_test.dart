import 'package:comparison_engine/comparison_engine.dart';
import 'package:test/test.dart';

void main() {
  test('todas las descripciones son neutrales y no vacías', () {
    const banned = ['fraude', 'estafa', 'trampa', 'ladrón', 'culpable'];
    for (final code in AnomalyCode.values) {
      expect(code.description, isNotEmpty);
      for (final w in banned) {
        expect(code.description.toLowerCase(), isNot(contains(w)),
            reason: code.name);
      }
    }
  });

  test('códigos requeridos existen', () {
    expect(
        AnomalyCode.values.map((e) => e.name),
        containsAll([
          'saltoGps',
          'precisionPobre',
          'vacioLargo',
          'ubicacionSimuladaReportada',
          'integridadFallida',
        ]));
  });

  test('aviso estándar menciona root/jailbreak y no prueba de fraude', () {
    expect(AnomalyCode.reviewNotice, contains('no prueba de fraude'));
    expect(AnomalyCode.reviewNotice, contains('root o jailbreak'));
  });

  group('MockLocationSignal', () {
    test('sin muestras o ninguna marcada -> null', () {
      expect(MockLocationSignal.summarize(const []), isNull);
      expect(
          MockLocationSignal.summarize(const [
            MockLocationSignal(sampleIndex: 0, isMocked: false),
            MockLocationSignal(sampleIndex: 1, isMocked: false),
          ]),
          isNull);
    });
    test('alguna marcada -> código', () {
      const s = [
        MockLocationSignal(sampleIndex: 0, isMocked: false),
        MockLocationSignal(sampleIndex: 1, isMocked: true),
        MockLocationSignal(sampleIndex: 2, isMocked: true),
      ];
      expect(MockLocationSignal.summarize(s),
          AnomalyCode.ubicacionSimuladaReportada);
      expect(MockLocationSignal.markedCount(s), 2);
    });
    test('descripción y disclaimer aclaran limitaciones', () {
      for (final t in [
        MockLocationSignal.disclaimer,
        AnomalyCode.ubicacionSimuladaReportada.description
      ]) {
        expect(t, contains('no una prueba'));
        expect(t, contains('root o jailbreak'));
        expect(t, contains('plataforma'));
      }
    });
  });
}
