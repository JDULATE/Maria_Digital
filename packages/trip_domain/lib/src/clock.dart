/// Reloj monociclo para marcas de tiempo deterministas.
///
/// El dominio no depende del reloj del sistema directamente: se inyecta un
/// `Clock` para que las pruebas sean deterministas (mismo flujo → mismo hash
/// de integridad).
abstract class Clock {
  /// Marca de tiempo actual en milisegundos desde epoch.
  int nowMs();
}

/// Reloj del sistema: usa DateTime.now(). Para producción.
class SystemClock implements Clock {
  const SystemClock();

  @override
  int nowMs() => DateTime.now().millisecondsSinceEpoch;
}

/// Reloj falso para pruebas: devuelve un tiempo fijo o controlado.
class FakeClock implements Clock {
  int _nowMs;

  FakeClock([this._nowMs = 1_000_000]);

  /// Avanza el reloj [milliseconds] milisegundos.
  void advance(int milliseconds) => _nowMs += milliseconds;

  @override
  int nowMs() => _nowMs;
}
