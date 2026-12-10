# FASE 5 — Perfil, historial, recibos y comparación manual

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Tareas: perfil local opcional del conductor con datos del vehículo y categoría tarifaria; uso invitado por defecto; historial local con filtros; resumen inmutable del viaje; recibo en PDF o archivo compartible local con ID de viaje, fecha y hora, duración, distancia, importe, paquete tarifario, calidad e integridad; exportación JSON/CSV para revisión técnica solo por decisión del usuario; **pantalla de comparación manual** (sección 1.2).

Pruebas: historial de invitado; CRUD del perfil; consistencia del recibo; privacidad de la exportación; migraciones de base de datos; acciones de borrado y exportación; la comparación no altera viajes propios.

Criterios de salida: el invitado usa el taxímetro completo; perfil opcional y local; sin login ni backend; recibos reproducibles y ligados a la versión tarifaria.
