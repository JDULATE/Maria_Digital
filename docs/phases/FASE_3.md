# FASE 3 — Motor tarifario determinista y paquetes de tarifas

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Tareas: extraer la metodología y resoluciones oficiales; documentar la fórmula exacta y su fuente (incluido banderazo/primer kilómetro); esquema del paquete tarifario; validación y versionado; motor en Dart puro con aritmética entera o de punto fijo; **política de redondeo tomada de la metodología (monedas de ₡5)**; instantánea del paquete al iniciar el viaje; mostrar vigencia y estado en la UI; paquete DEMO rotulado si la fórmula legal aún no está validada; importación offline de paquetes.

Pruebas: ejemplos de cálculo de las fuentes oficiales; condiciones de borde; redondeo con importes no múltiplos de ₡10; lógica de demora/tiempo; diferencias por categoría; paquete vencido; inmutabilidad de la tarifa de un viaje activo; mismos datos, mismo resultado.

Criterios de salida: cada fórmula mapea a una fuente oficial citada; sin importes fijos en la UI ni en la lógica; sin punto flotante para dinero; viaje offline con paquete instalado; sin afirmaciones de aprobación regulatoria.
