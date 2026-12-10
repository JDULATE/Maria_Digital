#!/usr/bin/env bash
set -e
R=JDULATE/Maria_Digital

create() {
  local title="$1"; shift
  local body="$1"; shift
  local labels="$1"; shift
  gh issue create --repo "$R" --title "$title" --body "$body" --label "$labels" >/dev/null
  echo "Created: $title"
}

create "Fase 0A — Auditoría del repositorio, descubrimiento legal y metodológico" \
"Entregables: matriz regulatoria, registro de fuentes, system overview, ADRs, matriz de dispositivos, estrategia de pruebas. Criterios de salida en docs/phases/FASE_0A.md." \
"phase:0a,type:research,priority:high"

create "Fase 0B — Spike técnico GPS en dispositivos reales" \
"App mínima en spikes/gps_spike. Requiere dispositivos reales. Informe en docs/spikes/GPS_SPIKE_REPORT.md." \
"phase:0b,type:research,area:gps,priority:high"

create "Legal: verificar publicación de la norma técnica del CTP (Decreto 45284, art. 5 inc. 9 / art. 57)" \
"Plazo legal hasta 12/12/2026. Registrar respuesta a la consulta del propietario. Fuente: docs/legal/SOURCES.md (S-10)." \
"area:legal,priority:high,type:research"

create "Legal: leer metodología ARESEP completa y documentar fórmula (banderazo/primer km, demora, redondeo)" \
"Fuentes S-12, S-13. Registrar fórmula exacta con citas antes de Fase 3." \
"area:fare,area:legal,priority:high,type:research"

create "Legal: revisar texto consolidado Ley 9078 (art. 2 def. 116; art. 35 inc. g)" \
"Verificar requisitos de taxímetro." \
"area:legal,type:research"

create "Legal: revisar obligaciones Ley 8968 aplicables a historiales de ubicación" \
"Minimización, consentimiento, retención, seguridad, derechos del titular." \
"area:legal,type:research"

create "Técnico: confirmar reglas de ubicación en segundo plano Android e iOS" \
"Documentar permisos y limitaciones por plataforma." \
"area:gps,type:research"

create "Técnico: selección y auditoría de plugin de ubicación (o canal de plataforma)" \
"Justificar dependencia (regla 2). Sin licencias dudosas." \
"area:gps,type:research"

create "Rendimiento: fijar presupuestos de batería, RAM, CPU, almacenamiento por viaje (RNF-015)" \
"Solo con mediciones reales del spike 0B y Fase 7. No inventar." \
"area:performance,priority:high,type:research"

create "Pruebas de campo GPS: rutas controladas repetidas en Android e iPhone" \
"Ver docs/testing/DEVICE_MATRIX.md y Fase 7." \
"area:gps,area:performance,type:research"

create "Mapa offline (opcional): evaluar licencias y costo de datos (ODbL, MapLibre)" \
"Solo si medición de costo lo justifica. Fuera del MVP base." \
"type:research"

create "Fase 1 (bloqueada): base Flutter y pantalla única" \
"No iniciar sin aprobación explícita tras cerrar Fase 0." \
"phase:1,type:feature"
