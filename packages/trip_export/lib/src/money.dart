/// Formato de dinero a partir de centavos enteros (nunca double).
///
/// Formato: `₡12.345,67` (punto como separador de miles, coma decimal).
String formatColones(int cents) {
  final negative = cents < 0;
  final abs = negative ? -cents : cents;
  final whole = abs ~/ 100;
  final frac = abs % 100;
  final digits = whole.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  final fracStr = frac.toString().padLeft(2, '0');
  return '${negative ? '-' : ''}₡$buf,$fracStr';
}

/// Fecha y hora fija y determinista `YYYY-MM-DD HH:MM:SS (UTC±hh:mm)`.
///
/// [offsetMinutes] por defecto -360 (Costa Rica, sin horario de verano).
String formatDateTime(int epochMs, {int offsetMinutes = -360}) {
  final dt = DateTime.fromMillisecondsSinceEpoch(
    epochMs,
    isUtc: true,
  ).add(Duration(minutes: offsetMinutes));
  String p(int v, [int w = 2]) => v.toString().padLeft(w, '0');
  final sign = offsetMinutes < 0 ? '-' : '+';
  final a = offsetMinutes.abs();
  return '${p(dt.year, 4)}-${p(dt.month)}-${p(dt.day)} '
      '${p(dt.hour)}:${p(dt.minute)}:${p(dt.second)} '
      '(UTC$sign${p(a ~/ 60)}:${p(a % 60)})';
}

/// Duración `HH:MM:SS`.
String formatDuration(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  String p(int v) => v.toString().padLeft(2, '0');
  return '${p(s ~/ 3600)}:${p((s % 3600) ~/ 60)}:${p(s % 60)}';
}

/// Distancia en km con 2 decimales, coma decimal (ej. `1,25 km`).
String formatKm(double meters) {
  final hundredths = (meters / 10).round(); // centésimas de km
  final whole = hundredths ~/ 100;
  final frac = (hundredths % 100).toString().padLeft(2, '0');
  return '$whole,$frac km';
}
