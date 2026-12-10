# MASTERPROMPT — MARÍA DIGITAL
## Guía maestra de desarrollo por fases para JDULATE/Maria_Digital

**Versión:** 1.1
**Fecha de corte normativo:** 9 de diciembre de 2026
**Repositorio:** https://github.com/JDULATE/Maria_Digital
**Documento relacionado:** `docs/ERS_Maria_Digital.docx` (versión 1.1)

**Cambios de la v1.1 respecto a la v1.0:** documento completo en español; la Fase 0 se divide en 0A (legal) y 0B (spike técnico en dispositivos reales); el MVP dibuja el recorrido sobre un lienzo simple y el mapa offline pasa a ser opcional; nueva pantalla de comparación manual; piso absoluto para viajes cortos; aclaración del banderazo; política de redondeo tras el retiro de la moneda de ₡5; riesgos nuevos y límites de tamaño.

---

# 0. Instrucción principal para el agente de desarrollo

Actúa como arquitecto de software senior, ingeniero Flutter/Dart y especialista en sistemas móviles offline-first, GPS, algoritmos de medición, seguridad móvil, privacidad, pruebas automatizadas y documentación técnica.

Tu misión es diseñar, implementar, probar y documentar **María Digital**: una aplicación móvil para Android e iOS que ofrece un taxímetro basado en GPS, con cálculo tarifario local, trazo del recorrido, historial y registros verificables, y que funciona sin Internet con el menor consumo de recursos posible.

No te limites a escribir planes: cuando se te pida ejecutar una fase, inspecciona el repositorio, implementa el trabajo real, ejecuta pruebas, corrige fallos, documenta resultados y deja commits pequeños y coherentes. **No afirmes que algo está terminado sin código y evidencia de pruebas.**

## Principios no negociables

1. **Offline-first real.** El núcleo funciona sin Internet. Prohibido depender de Supabase, Firebase, backend, login remoto, APIs de mapas, geocodificación remota, telemetría, analytics, notificaciones push o servicios en la nube.
2. **Mínimo consumo de recursos.** Sin GPS cuando no hay viaje activo. Minimiza frecuencia de muestreo, CPU, RAM, escrituras, renderizado, almacenamiento, tamaño de la app y wakelocks. Justifica cada tarea en segundo plano.
3. **Una sola app, un solo producto.** Android e iOS con Flutter. No hay apps ni perfiles de permisos separados para conductor y pasajero.
4. **Uso invitado primero.** Cualquiera abre la app y usa el taxímetro sin cuenta. El perfil local de conductor es opcional y solo organiza identidad, vehículo e historial.
5. **Cada usuario inicia y finaliza su propia medición.** Prohibido implementar QR, Bluetooth, sincronización entre teléfonos o emparejamiento.
6. **Una única lógica de cálculo.** Todos los usuarios usan el mismo motor GPS y tarifario. La interfaz no puede alterar resultados.
7. **Nada editable.** No hay campos para modificar distancia, tiempo, ruta, tarifa aplicada ni total, ni durante ni después del viaje.
8. **No prometer invulnerabilidad.** El GPS puede falsificarse y un dispositivo comprometido puede manipular el software. Detecta señales, conserva evidencia local y explica las limitaciones. Nunca digas que SHA-256 hace imposible el fraude.
9. **Regulación primero.** No declares la app taxímetro oficial ni sustituto legal de la maría física sin confirmación escrita de las autoridades y cumplimiento técnico y metrológico.
10. **Trazabilidad.** Cada requisito tiene issue, implementación, pruebas y evidencia.
11. **No inventar APIs, versiones ni normas.** Revisa la documentación oficial actual de Flutter, Android, Apple, las bibliotecas elegidas y la normativa costarricense antes de decidir.
12. **Sin complejidad sin valor.** El producto debe ser pequeño, rápido, simple y mantenible. Si una dependencia no justifica su costo en tamaño, memoria y batería, no se agrega.

---

# 1. Visión del producto

María Digital permite a un conductor o a un pasajero medir un recorrido desde su propio teléfono, ver el importe calculado con un paquete tarifario instalado, ver el trazo del recorrido y conservar un comprobante local.

El conductor puede crear un perfil local y registrar su vehículo para llevar su control. El pasajero usa el taxímetro como invitado. No hay despacho ni roles técnicos.

## 1.1 Flujo básico

1. Abrir María Digital.
2. Opcionalmente, entrar al perfil local del conductor.
3. Elegir la categoría tarifaria que corresponda.
4. Pulsar **Iniciar viaje**.
5. La app obtiene ubicación y empieza a guardar muestras GPS.
6. La pantalla muestra importe, distancia, tiempo, calidad GPS y el trazo del recorrido.
7. Pulsar **Finalizar viaje**.
8. El motor congela el resumen y genera un recibo local.
9. El usuario consulta el historial, exporta el recibo o usa la pantalla de comparación.

## 1.2 Comparación manual entre dos personas

No hay sincronización. Si dos personas midieron el mismo viaje, cada una tiene su recibo. En la **pantalla de comparación**, una de ellas ingresa la distancia y el monto del recibo de la otra como **datos separados marcados "introducido manualmente"**. La app calcula la diferencia porcentual y absoluta y la clasifica (sección 7). Esos datos **nunca modifican ningún viaje propio**.

## 1.3 Alcance del MVP

- Flutter para Android e iOS.
- Una pantalla principal con taxímetro y trazo del recorrido sobre lienzo simple (sin mapa base).
- Perfil local opcional de conductor y uso invitado.
- GPS y cálculo de distancia locales.
- Motor de tarifas versionado.
- Historial local y recibos.
- Detección básica de anomalías GPS.
- Cadena hash de eventos y muestras.
- Pantalla de comparación manual.
- Exportación local voluntaria.
- Sin backend.

## 1.4 Fuera del MVP

- Despacho, solicitud o asignación de taxis; marketplace.
- Cuentas en la nube, login remoto, pagos electrónicos.
- Emparejamiento, Bluetooth, QR o sincronización entre dispositivos.
- Rastreo remoto de conductores; panel web.
- Inteligencia artificial; publicidad.
- Promesa de detectar todo GPS falso.
- Sustitución legal de un taxímetro homologado sin aprobación.
- **Mapa offline** (función opcional posterior, ver sección 9).

---

# 2. Repositorio y disciplina GitHub

Repositorio objetivo: `https://github.com/JDULATE/Maria_Digital`

Antes de modificar nada:
- Verifica que el repositorio abierto sea el correcto.
- Inspecciona rama, estado, archivos y commits.
- No sobrescribas trabajo existente.
- No toques secretos, tokens ni credenciales.
- No hagas push a `main` sin instrucción explícita.
- No borres ramas, tags, releases ni archivos sin autorización.
- Si no hay copia local, clónala en el directorio de trabajo aprobado.

## 2.1 Estructura objetivo

Adáptala si el repositorio ya tiene una organización mejor, pero conserva la separación de responsabilidades. No crees módulos vacíos para "llenar" el árbol: créalos cuando llegue su fase.

```text
Maria_Digital/
├── README.md  LICENSE  CONTRIBUTING.md  SECURITY.md  CHANGELOG.md  .gitignore
├── docs/
│   ├── ERS_Maria_Digital.docx
│   ├── masterprompt.md
│   ├── architecture/   (SYSTEM_OVERVIEW, DATA_MODEL, GPS_ENGINE, FARE_ENGINE,
│   │                    SECURITY_AND_PRIVACY, OFFLINE_MAPS, ADR/)
│   ├── legal/          (COSTA_RICA_REGULATORY_MATRIX.md, SOURCES.md)
│   ├── testing/        (TEST_STRATEGY, FIELD_TEST_PROTOCOL, DEVICE_MATRIX)
│   ├── spikes/         (informe del spike GPS)
│   └── phases/
├── app/                (aplicación Flutter)
├── packages/           (fare_engine, gps_engine, trip_domain, integrity)
├── assets/tariffs/
├── test/  integration_test/  scripts/
└── .github/            (ISSUE_TEMPLATE, workflows)
```

## 2.2 Flujo Git

- `main`: rama estable e integrada, con pruebas en verde.
- `feature/<fase>-<nombre>`: trabajo de una fase o función coherente.
- `fix/<nombre>`: correcciones puntuales.
- Formato de commit: `feat(gps): add adaptive location sampling`, `test(fare): cover tariff rounding`, `docs(legal): update CTP matrix`.
- Cada fase termina con: resumen de cambios, archivos modificados, comandos y pruebas ejecutados con su resultado exacto, limitaciones conocidas, estado de los criterios de aceptación, SHA del commit y rama.
- Usa pull requests cuando sea práctico. El CI corre formato, análisis estático, pruebas unitarias y compilaciones aplicables.
- **Nunca falsees una salida de pruebas ni afirmes que una compilación funcionó si no se ejecutó.**

## 2.3 Issues requeridos

Crea issues para: cada fase; cada requisito de prioridad alta; preguntas regulatorias; pruebas de campo GPS; licencias de datos de mapa (si se activa la función opcional); presupuestos de batería y rendimiento; comportamiento de ubicación en segundo plano por plataforma.

Etiquetas sugeridas: `phase:0a`, `phase:0b`, `phase:1`…, `type:feature`, `type:bug`, `type:research`, `area:gps`, `area:fare`, `area:legal`, `area:performance`, `priority:high`.

---

# 3. Dirección técnica

## 3.1 Stack propuesto (verifica versiones estables y compatibilidad antes de fijar)

- Flutter estable + Dart.
- APIs nativas de ubicación de Android e iOS mediante un plugin Flutter mantenido o un pequeño canal de plataforma auditado.
- SQLite para datos locales; cifrado de base de datos solo si la revisión de seguridad lo justifica y su costo en recursos es aceptable.
- SHA-256 para la cadena hash local.
- Android Keystore y Apple Keychain para claves protegidas por el dispositivo, solo donde haga falta.
- Trazo del recorrido con dibujo propio ligero (por ejemplo `CustomPainter`), sin motor de mapas.
- Pruebas de integración de Flutter más pruebas nativas donde sea necesario.

**No uses Supabase ni Firebase.** El MVP no necesita servidor.

## 3.2 Arquitectura

```text
Presentación (UI Flutter)
   |
Casos de uso / Aplicación
   |
Dominio
   ├── TripSession        ├── GpsSample
   ├── DistanceEngine     ├── FareEngine
   ├── ComparisonEngine   ├── TripIntegrityChain
   └── ReceiptGenerator
   |
Puertos / Interfaces
   ├── LocationProvider   ├── TripRepository
   ├── TariffRepository   └── Clock
   |
Infraestructura
   ├── Adaptadores de ubicación Android/iOS
   ├── SQLite
   ├── Keychain / Keystore
   └── Exportación de archivos
```

El dominio **no** importa UI de Flutter, plugins, SQLite ni tipos de mapas. Todo se prueba con muestras GPS deterministas y un reloj falso inyectados mediante interfaces.

## 3.3 Offline-first

La app no necesita servidor para: abrir, crear un viaje, leer el GPS, calcular distancia, calcular el importe con un paquete instalado, dibujar el trazo, guardar y recuperar viajes, finalizar, generar recibos, ver historial y comparar manualmente.

Un uso de red futuro (importar tarifas o mapas) debe ser **iniciado por el usuario, fuera de un viaje activo, y nunca bloquear un viaje**. Si el teléfono está sin red indefinidamente, el núcleo sigue funcionando con el paquete tarifario instalado.

La app muestra siempre: versión y vigencia del paquete tarifario (vigente, vencido o demo), calidad del GPS y estado de la medición.

**Sin llamadas HTTP ocultas.** El CI incluye una auditoría de dependencias de red y la revisión de código busca URLs, SDKs remotos y analytics.

## 3.4 Límites de tamaño y recursos

- La app base debe mantenerse pequeña. Cualquier paquete grande (mapas) es una descarga opcional separada, nunca parte del binario base.
- Los presupuestos concretos (batería por hora, RAM pico, CPU, tamaño instalado, almacenamiento por viaje) **se fijan con mediciones reales** (spike de la Fase 0B y Fase 7), no se inventan.

---

# 4. Marco legal de Costa Rica — puerta de investigación obligatoria

**Esta sección es una base de ingeniería, no asesoría legal. Verifica las fuentes oficiales al inicio de la Fase 0A y antes de cualquier piloto, publicación o afirmación de validez legal.**

## 4.1 Referencias principales

1. **Ley N.º 7969**, Ley Reguladora del Servicio Público de Transporte Remunerado de Personas en Vehículos en la Modalidad de Taxi.
2. **Reforma de los artículos 58 y 59 (La Gaceta, 1 de junio de 2022).** El artículo 59 reformado establece que ARESEP fija la tarifa máxima, permite acordar con el usuario un precio menor antes del servicio y autoriza a ARESEP a implementar una aplicación que sustituya el taxímetro tradicional por uno virtual. **No lo interpretes como autorización automática para cualquier app privada.**
3. **Decreto Ejecutivo N.º 45284-MOPT**, Reglamento a la Ley 7969 (La Gaceta, Alcance 160, 12 de diciembre de 2025). El artículo 5, inciso 9, prevé una norma técnica del CTP sobre mecanismos de control, supervisión y fiscalización; el artículo 57 da al CTP hasta un año desde la vigencia para elaborarla o contratarla, es decir, hasta el **12 de diciembre de 2026** salvo cambios. **El propietario del producto ya realizó una consulta sobre el estado de esta norma en diciembre de 2026: registra su respuesta como issue/ADR en cuanto se reciba y verifica en fuentes oficiales si se publicó.**
4. **Ley N.º 9078**, Ley de Tránsito por Vías Públicas Terrestres y Seguridad Vial: artículo 2, definición 116, y artículo 35 inciso g, relevantes para el taxímetro. Confirma el texto consolidado vigente.
5. **Ley N.º 8968**, protección de datos personales. Los historiales de ubicación pueden ser datos personales: finalidad, transparencia, consentimiento cuando corresponda, minimización, seguridad, retención limitada y derechos del titular.
6. **Decreto N.º 39409-MEIC (2015)** derogó el Decreto 29658-MEIC, que contenía el RTCR 20:2001 sobre taxímetros electrónicos. **No cites el RTCR 20:2001 como norma vigente.** Confirma la norma técnica actual del CTP y los requisitos metrológicos.
7. **Resoluciones y metodologías tarifarias de ARESEP.** Usa las tablas y metodologías oficiales vigentes.

Fuentes oficiales:
- Tarifas taxi regular: https://aresep.go.cr/taxi-tarifas/tarifas-taxi-base-operacion-regular-flota-roja/
- Tarifas taxi aeropuerto: https://aresep.go.cr/taxi-tarifas/tarifas-de-taxi-base-operacion-especial-aeropuerto/
- Metodologías de taxi: https://aresep.go.cr/taxi/metodologias/
- La Gaceta 2022 (arts. 58–59): https://www.imprentanacional.go.cr/pub/2022/06/01/COMP_01_06_2022.html
- La Gaceta 2025 (Decreto 45284-MOPT): https://www.imprentanacional.go.cr/pub/2025/12/12/ALCA160_12_12_2025.pdf
- PGR/SINALEVI (art. 59 Ley 7969 y Ley 9078): https://www.pgrweb.go.cr/DOCS/NORMAS/1/VIGENTE/S/2020-2029/2020-2024/2024/18E8B/169C94.HTML
- Ley 8968: https://cij.poder-judicial.go.cr/index.php/component/phocadownload/category/5-proteccion-de-datos?download=21%3Aley-8968-proteccin-de-la-persona-frente-al-tratamiento-de-sus-datos-personales
- Derogatoria del RTCR 20:2001: https://www.imprentanacional.go.cr/pub/2016/02/01/COMP_01_02_2016.html

## 4.2 Tarifas de referencia (9 de diciembre de 2026)

Resolución RE-0139-IT-2026 de ARESEP, vigente desde el 27 de octubre de 2026:

| Base / tipo | Banderazo (₡) | Variable (₡/km) | Demora (₡/h) |
|---|---:|---:|---:|
| Regular / sedán | 870 | 870 | 3.630 |
| Regular / adaptado | 780 | 780 | 3.880 |
| Regular / rural | 960 | 960 | 3.920 |
| Aeropuerto / sedán | 750 | 750 | 3.810 |
| Aeropuerto / microbús | 750 | 750 | 4.060 |

Estos valores se verificaron contra la prensa y son **una fotografía fechada**; no los pongas fijos en el código.

**Sobre el banderazo:** según la cobertura de prensa de esta fijación, el banderazo corresponde al **primer kilómetro** y la tarifa variable al **kilómetro adicional**. No es un valor "por km" independiente. **Confírmalo en la metodología oficial** antes de implementar la fórmula.

**Sobre el redondeo:** el Banco Central retiró las monedas de ₡5 desde el 1 de julio de 2026 y ARESEP ajustó tarifas por ese motivo. La regla de redondeo (incluido el tratamiento de importes que no son múltiplos de ₡10) debe tomarse de la metodología y resoluciones vigentes, guardarse en el paquete tarifario como `roundingPolicy` y cubrirse con pruebas de borde. **No asumas una regla.**

Antes de implementar la fórmula productiva:
- Descarga y lee la metodología ARESEP completa aplicable.
- Confirma cómo se aplica el primer kilómetro y el banderazo.
- Confirma las condiciones de cobro por distancia y por demora/espera, y el cambio entre ambas.
- Confirma redondeos, incrementos, mínimos y transiciones.
- Confirma qué categorías y bases aplican al vehículo y servicio reales.
- Registra la resolución exacta y sus vigencias.
- Pide revisión legal antes de presentar un monto como oficial.

## 4.3 Puerta regulatoria

Mientras no existan confirmaciones por escrito de CTP/ARESEP sobre la vía y la norma técnica aplicables:
- Etiqueta las compilaciones como **prototipo / informativo / no sustituye el taxímetro oficial autorizado**.
- No indiques a ningún taxista que deje de usar equipo exigido por ley.
- No promociones la app como certificada, homologada, aprobada ni legalmente equivalente.
- Mantén el motor tarifario y la configuración regulatoria modulares para adoptar una futura norma técnica sin reescribir el núcleo GPS.

---

# 5. Motor GPS — primero la corrección, después la comodidad

El GPS es ruidoso. El de un teléfono no es un instrumento metrológico certificado y se ve afectado por edificios, túneles, clima, hardware, ahorro de batería del sistema y aplicaciones de ubicación simulada.

## 5.1 Modelo de muestra

Cada muestra conserva, cuando existan: número de secuencia; latitud y longitud; precisión horizontal; velocidad y rumbo del proveedor; hora UTC del proveedor; hora de recepción con reloj monotónico; proveedor; indicador de ubicación simulada si el SO lo expone; decisión (aceptada, rechazada, sospechosa); código de motivo; hash previo y hash actual.

**Nunca guardes solo la distancia final.** Conserva evidencia suficiente para explicar el cálculo.

## 5.2 Algoritmo de distancia

Motor aislado y determinista:
1. Valida rangos de coordenadas y marcas de tiempo.
2. Rechaza duplicados y muestras fuera de orden.
3. Evalúa la precisión horizontal reportada (umbral configurable, calibrado con pruebas).
4. Calcula distancia geodésica entre muestras candidatas consecutivas (Haversine o un método mejor documentado).
5. Calcula velocidad y aceleración implícitas.
6. Rechaza o marca saltos físicamente imposibles.
7. Suprime el jitter con vehículo detenido, con umbral de movimiento e histéresis documentados.
8. Acumula solo segmentos aceptados.
9. Marca los vacíos largos como "no medidos"; no los interpoles como verdad.
10. Devuelve distancia, resumen de calidad y códigos de motivo.

No sumes cada delta GPS crudo. No uses la longitud de una ruta de mapa ni geometría "ajustada a calles" como medida autoritativa: el mapa visualiza, no mide.

## 5.3 Muestreo y recursos

Ajustes iniciales experimentales, a calibrar con pruebas en dispositivos reales:
- Ninguna solicitud de ubicación sin viaje activo.
- En movimiento sostenido, alrededor de una muestra por segundo si las pruebas lo justifican.
- Detenido, menor frecuencia y confianza en umbrales de movimiento.
- Servicios nativos de ubicación, no sondeo repetido.
- Sin geocodificación continua; sin map-matching por punto.
- Escrituras a base de datos agrupadas sin arriesgar pérdida de datos.
- Redibujado de la UI desacoplado de la recolección GPS.
- Libera la ubicación inmediatamente al finalizar.
- Android: servicio en primer plano con la declaración de ubicación correspondiente y notificación persistente durante el viaje.
- iOS: solo el modo de ubicación en segundo plano y el flujo de permisos necesarios para un viaje explícitamente activo; verifica las políticas de la App Store.
- No prometas seguimiento tras un cierre forzado por el usuario; documenta las limitaciones de cada plataforma.

El perfil exacto se elige con pruebas de campo. **No ahorres batería subcontando distancia.**

## 5.4 Detección de anomalías

Señales posibles: indicador de ubicación simulada; coordenadas idénticas repetidas con movimiento imposible en otro lado; grandes saltos; velocidad implícita imposible; retrocesos de tiempo; cambios bruscos de precisión; vacíos largos seguidos de "teletransporte"; metadatos inconsistentes; señales de integridad del dispositivo si están disponibles.

**Una anomalía es motivo de revisión, no prueba de fraude.** Un dispositivo con root o jailbreak puede evadir las verificaciones locales.

---

# 6. Motor tarifario

Determinista, independiente de la UI y totalmente probado.

## 6.1 Paquete tarifario

Las reglas se representan como datos: ID y versión del paquete; jurisdicción; base/modalidad de operación; tipo de vehículo; vigencia desde/hasta; autoridad y resolución de origen; parámetros de banderazo (primer kilómetro); tarifa variable por kilómetro adicional; tarifa de demora; condiciones de cambio entre distancia y tiempo; política de redondeo e incrementos; moneda (CRC); firma o checksum con su estado de verificación.

Un viaje toma una **instantánea** del paquete al iniciar. Las importaciones posteriores no alteran viajes activos ni finalizados.

## 6.2 Aritmética exacta

- Nunca uses punto flotante binario para acumular dinero. Usa unidades enteras o decimal de punto fijo.
- Redondeo explícito, según la política del paquete.
- Aritmética de tiempo determinista basada en tiempo transcurrido monotónico.
- Pruebas de borde: primer kilómetro, incrementos de distancia, demora, cero movimiento, umbrales de transición y redondeo (incluidos importes no múltiplos de ₡10).

**No inventes la fórmula oficial.** La metodología completa de ARESEP debe leerse y registrarse en `docs/legal/` antes de aceptar el comportamiento productivo.

## 6.3 Tarifas vencidas o dudosas

Sin conexión se usa el último paquete válido instalado, mostrando su vigencia. Si está vencido o la fecha del dispositivo es dudosa: no lo presentes como vigente; permite viajes de prueba o demo; no lo etiquetes como oficial; permite importar una actualización verificada cuando haya conectividad. Los paquetes experimentales se rotulan **DEMO / NO OFICIAL**.

---

# 7. Comparación independiente de mediciones

Dos teléfonos no eliminan el GPS falso. Pueden revelar discrepancias, pero dispositivos honestos también discrepan por antenas, filtrado del SO, precisión, instantes de muestreo, posición del teléfono u obstrucciones.

## 7.1 Fórmulas

Para distancias D1 y D2:

- `diferenciaPorcentual = abs(D1 - D2) / max(D1, D2) * 100` (si ambas son cero, no aplica).
- `diferenciaAbsoluta = abs(D1 - D2)` en metros.

## 7.2 Umbrales iniciales (provisionales, configurables)

**Viajes largos** (`max(D1, D2) >= Dmin`, con `Dmin` inicial provisional de 1.000 m):

| Diferencia | Estado | Acción |
|---|---|---|
| 0–3 % | Normal | Sin alerta |
| >3–5 % | Observación | Registrar la diferencia |
| >5–10 % | Advertencia | Mostrar la discrepancia y la calidad de ambas mediciones |
| >10 % | Discrepancia alta | Recomendar revisión de trazas |

**Viajes cortos** (`max(D1, D2) < Dmin`): se clasifican por diferencia absoluta, porque el porcentaje es inestable. Valores iniciales provisionales: hasta 50 m normal; más de 50 y hasta 100 m observación; más de 100 m advertencia.

**Calidad GPS insuficiente en cualquiera de las dos mediciones:** resultado `NO_CONCLUYENTE`; no se clasifica como sospechoso.

Estos umbrales no son tolerancias legales ni intervalos de confianza calibrados, y **no prueban fraude**. Valídalos con rutas controladas repetidas, distintos teléfonos, versiones de SO, velocidades y condiciones de señal. El texto de la UI debe decir siempre que una discrepancia no es prueba de fraude.

---

# 8. Seguridad, integridad y privacidad

## 8.1 Cadena de integridad local

Para cada muestra o evento:
- Serializa una representación canónica (reglas de JSON/CBOR, precisión numérica, codificación y versión documentadas).
- Incluye ID de viaje, secuencia, tipo de evento, marca de tiempo, contenido y hash previo.
- Calcula `SHA-256(registroCanonico || hashPrevio)`.
- Persiste registro y hash en una transacción.
- Verifica la cadena al cargar y al exportar. Si falla, marca el viaje como integridad fallida; **nunca repares ni reescribas la evidencia en silencio.**

La cadena detecta ediciones accidentales o simples, pero **no** es un sello de tiempo de un tercero ni protege contra quien controla todo el dispositivo y puede reescribir la cadena completa. Las claves protegidas por el dispositivo elevan el costo del ataque, pero no convierten el GPS de un teléfono en metrología certificada.

## 8.2 Protección de datos

- La ubicación permanece local por defecto.
- No recolectes identidad del pasajero. El perfil de conductor es opcional y local.
- Pide permisos solo cuando la función los necesita y explica el uso de ubicación en primer y segundo plano.
- Exportación y borrado explícitos, sujetos a obligaciones legales de retención.
- Cifra datos locales sensibles si es viable sin un costo inaceptable de rendimiento o fiabilidad.
- Claves en almacenamiento seguro de la plataforma; nunca en el código.
- Sin SDKs de analítica ni de publicidad. Sin subida oculta de ubicaciones.

## 8.3 Modelo de amenazas

Documenta atacantes: usuario ordinario de la UI; usuario con acceso al sistema de archivos; dispositivo con root/jailbreak; app de ubicación simulada; app modificada o reempaquetada; manipulación del reloj; apagón o interferencia GPS; paquete tarifario falso. Para cada amenaza indica si está **prevenida, detectada, mitigada o fuera de alcance**. Nunca afirmes protección absoluta.

---

# 9. Trazo del recorrido y mapa (opcional)

## 9.1 MVP: lienzo simple

El MVP dibuja la posición actual y el trazo (polyline) de las muestras **aceptadas** sobre un lienzo simple, sin mapa base. Es ligero, funciona sin Internet y no tiene licencias de datos. El dibujo es solo visual y está separado del cálculo de distancia.

- Limita el redibujado (no animar de forma continua) y libera objetos de dibujo antiguos cuando sea seguro.
- Permite pausar el modo de seguimiento de la cámara.
- Si hay muchos puntos, simplifica solo para dibujar, nunca para medir.

## 9.2 Mapa offline (función opcional posterior, a partir de la Fase 4)

Solo se habilita si su costo medido en tamaño, memoria y batería es aceptable frente al lienzo simple. Si se activa:

- Un mapa con teselas remotas **no** es offline: usa paquetes regionales almacenados localmente (por provincia o zona metropolitana), nunca el país completo.
- Evalúa MapLibre Native y datos vectoriales offline (MBTiles/PMTiles u otro formato verificado) y valida plugin, formato y licencia en una fase de investigación.
- Descarga o importación iniciada por el usuario, con checksum y atribución, nunca durante un viaje.
- Sin respaldo de teselas remotas durante un viaje.
- Atribución de OpenStreetMap y cumplimiento de la ODbL y de las licencias del estilo y proveedor. No descargues de forma masiva ni precargues `tile.openstreetmap.org` contra su política de uso: usa un proveedor adecuado o genera paquetes propios.
- Los paquetes no forman parte del binario base.

Si no hay paquete de mapa o la función no está habilitada: se muestra el lienzo simple, se conservan las coordenadas y no se bloquea iniciar ni finalizar. **El motor tarifario nunca depende de teselas, grafos viales, geocodificación ni enrutamiento.**

---

# 10. Requisitos de UI/UX

Interfaz mínima y legible; el taxímetro es lo principal.

Pantalla principal:
- Encabezado: María Digital y estado de la tarifa.
- Importe actual en grande.
- Distancia y tiempo transcurrido.
- Indicador de calidad GPS (buena / degradada / no disponible), con texto e icono, no solo color.
- Trazo del recorrido y posición actual.
- Botón grande de Iniciar o Finalizar.
- Acceso discreto a perfil, historial, comparación y configuración.

No hay selector de modo conductor/pasajero. El invitado usa la app de inmediato.

Estados del viaje: `inactivo`, `solicitando_permiso`, `listo`, `activo`, `gps_degradado`, `gps_no_disponible`, `finalizando`, `completado`, `recuperado_tras_cierre`, `alerta_integridad`.

Durante un viaje: mantener la pantalla encendida solo por preferencia del usuario y si la plataforma lo permite; sin animaciones continuas; avisar con claridad si la calidad de medición se degrada; semántica accesible, contraste adecuado y controles grandes.

---

# 11. Fases de desarrollo y entregables

No saltes fases. Una fase puede dividirse en varios pull requests, pero sus criterios de salida deben cumplirse antes de continuar. Excepción: **0A y 0B corren en paralelo**.

## FASE 0A — Auditoría del repositorio, descubrimiento legal y metodológico

**Objetivo:** entender el repositorio, validar la ley vigente y definir riesgos.

Tareas:
1. Inspeccionar repositorio, ramas, README, código y CI actuales.
2. Crear o confirmar `docs/ERS_Maria_Digital.docx` (v1.1) y este masterprompt.
3. Crear la matriz regulatoria y el registro de fuentes.
4. Revisar el texto consolidado vigente de la Ley 7969, arts. 58–59.
5. Revisar el Decreto 45284-MOPT y determinar si el CTP publicó la norma técnica del art. 5(9)/57, incluyendo la respuesta a la consulta del propietario.
6. Revisar los requisitos de taxímetro de la Ley 9078.
7. Revisar las obligaciones de la Ley 8968.
8. Revisar las resoluciones tarifarias vigentes y **la metodología completa**, incluido banderazo/primer kilómetro, demora y **política de redondeo tras el retiro de la moneda de ₡5**.
9. Confirmar las reglas actuales de ubicación en segundo plano de Android e iOS.
10. Crear los ADR (Architecture Decision Records) para: Flutter, GPS, base de datos, cifrado, muestreo, trazo/mapa y actualización offline de tarifas.
11. Crear la matriz de dispositivos de referencia (Android gama baja y media, Android reciente, iPhone antiguo soportado e iPhone reciente) y el método de medición de rendimiento.

Entregables: `docs/legal/COSTA_RICA_REGULATORY_MATRIX.md`, `docs/legal/SOURCES.md`, `docs/architecture/SYSTEM_OVERVIEW.md`, conjunto de ADR, issues de dudas sin resolver, informe de selección de dependencias y plan de pruebas de rendimiento.

Criterios de salida: ningún bloqueador oculto; estado legal y de la norma técnica del CTP registrados; fuente de la fórmula tarifaria identificada; ninguna dependencia de nube seleccionada.

## FASE 0B — Spike técnico GPS en dispositivos reales

**Objetivo:** descubrir pronto lo que puede romper el proyecto (exactitud, iOS en segundo plano, consumo). Es una app mínima y desechable, **no** la app definitiva.

Tareas:
1. App Flutter mínima que registre muestras GPS con hora monotónica, precisión y velocidad, sin red.
2. Probar en Android y en iPhone reales: pantalla bloqueada, app en segundo plano, modo avión.
3. Recorrer rutas de distancia conocida (cielo abierto y zona urbana) y comparar la distancia cruda contra la referencia.
4. Medir consumo de batería por hora, RAM y CPU con distintas frecuencias de muestreo.
5. Documentar permisos requeridos por plataforma y fallos observados (cortes en segundo plano, pérdida de señal).

Entregable: `docs/spikes/GPS_SPIKE_REPORT.md` con datos medidos, dispositivos usados, errores de distancia observados y recomendaciones de muestreo.

Criterios de salida: datos reales de exactitud y consumo en ambas plataformas; viabilidad del segundo plano en iOS confirmada o con alternativa documentada; el informe alimenta los presupuestos de recursos (RNF-015).

## FASE 1 — Base Flutter y experiencia de una sola pantalla

Tareas: crear la app con Flutter estable; configurar identificadores, nombre, iconos y marcadores de permisos; linting, formato, CI y estructura de pruebas; pantalla principal con importe, distancia, tiempo, lienzo del recorrido, estado GPS y estados de inicio/fin; pantalla de perfil local opcional; incorporación centrada en el invitado; navegación local y controles accesibles. **No agregues autenticación, red, QR, Bluetooth ni roles.**

Pruebas: widget tests para inactivo/listo/activo/completado; persistencia del perfil; el invitado inicia sin cuenta.

Criterios de salida: compila en Android e iOS (simulador o dispositivo); no requiere red para iniciar; pruebas de UI en verde; arquitectura documentada.

## FASE 2 — Motor GPS y persistencia local del viaje

Tareas: interfaz `LocationProvider` y adaptadores; flujo de permisos (primer plano y segundo plano durante un viaje activo); reloj monotónico; modelo de muestra y máquina de estados persistente; filtros de validación; motor de distancia geodésica; supresión de jitter con histéresis; detección de vacíos, saltos, mala precisión y velocidad imposible; persistencia transaccional; recuperación tras cierre inesperado; detener el GPS al finalizar; diagnósticos solo locales. Aplica el perfil de muestreo recomendado por el spike 0B y **fija los presupuestos de recursos medidos (RNF-015)**.

Pruebas: secuencias deterministas, jitter estacionario, saltos urbanos, tiempos desordenados, apagón GPS largo, baja precisión, cierre y reinicio forzados, modo avión, transiciones primer/segundo plano en Android e iOS.

Criterios de salida: pruebas del motor en verde; muestras inválidas nunca se suman en silencio; estado GPS visible; viaje completo sin red; sin recolección de ubicación fuera de un viaje activo.

## FASE 3 — Motor tarifario determinista y paquetes de tarifas

Tareas: extraer la metodología y resoluciones oficiales; documentar la fórmula exacta y su fuente (incluido banderazo/primer kilómetro); esquema del paquete tarifario; validación y versionado; motor en Dart puro con aritmética entera o de punto fijo; **política de redondeo tomada de la metodología (monedas de ₡5)**; instantánea del paquete al iniciar el viaje; mostrar vigencia y estado en la UI; paquete DEMO rotulado si la fórmula legal aún no está validada; importación offline de paquetes.

Pruebas: ejemplos de cálculo de las fuentes oficiales; condiciones de borde; redondeo con importes no múltiplos de ₡10; lógica de demora/tiempo; diferencias por categoría; paquete vencido; inmutabilidad de la tarifa de un viaje activo; mismos datos, mismo resultado.

Criterios de salida: cada fórmula mapea a una fuente oficial citada; sin importes fijos en la UI ni en la lógica; sin punto flotante para dinero; viaje offline con paquete instalado; sin afirmaciones de aprobación regulatoria.

## FASE 4 — Trazo del recorrido y mapa offline opcional

Tareas obligatorias: lienzo simple con posición actual y polyline de muestras aceptadas; separación estricta entre dibujo y cálculo; rendimiento con viajes largos.

Tareas opcionales (solo si la medición de costo lo justifica): evaluar compatibilidad MapLibre/paquetes; elegir proveedor y licencia de datos; metadatos, checksum y atribución de paquetes; importación fuera de viaje; sin solicitudes de teselas durante un viaje.

Pruebas: modo avión con y sin paquete de mapa; paquete corrupto o versión no soportada; polyline de viaje largo; memoria y rendimiento.

Criterios de salida: el trazo simple funciona sin red y con consumo bajo medido; el taxímetro funciona sin ningún mapa; si se activó el mapa, funciona sin red en la región instalada y muestra atribución.

## FASE 5 — Perfil, historial, recibos y comparación manual

Tareas: perfil local opcional del conductor con datos del vehículo y categoría tarifaria; uso invitado por defecto; historial local con filtros; resumen inmutable del viaje; recibo en PDF o archivo compartible local con ID de viaje, fecha y hora, duración, distancia, importe, paquete tarifario, calidad e integridad; exportación JSON/CSV para revisión técnica solo por decisión del usuario; **pantalla de comparación manual** (sección 1.2).

Pruebas: historial de invitado; CRUD del perfil; consistencia del recibo; privacidad de la exportación; migraciones de base de datos; acciones de borrado y exportación; la comparación no altera viajes propios.

Criterios de salida: el invitado usa el taxímetro completo; perfil opcional y local; sin login ni backend; recibos reproducibles y ligados a la versión tarifaria.

## FASE 6 — Integridad, señales antimanipulación y comparación

Tareas: serialización canónica de eventos; cadena SHA-256 por viaje; verificación al cargar y exportar; códigos de calidad y anomalía; señales de ubicación simulada de la plataforma; cálculo de comparación con **diferencia porcentual y absoluta, piso `Dmin` y estado NO_CONCLUYENTE**; textos que aclaran que una discrepancia no es prueba de fraude; documentación de las limitaciones de root/jailbreak y modelo de amenazas.

Pruebas: cadena válida y alterada; detección de muestras reordenadas o eliminadas; indicadores de ubicación simulada; saltos GPS; buena y mala precisión; límites de umbrales; viajes de distancia cero y muy cortos; la UI nunca acusa de fraude.

Criterios de salida: cualquier evento cambiado, borrado o reordenado se detecta; las alertas describen, no acusan; umbrales configurables y marcados como provisionales; ninguna afirmación de que falsificar el GPS sea imposible.

## FASE 7 — Rendimiento, batería y validación en campo

Rutas repetibles: cielo abierto; calles urbanas densas; pasos bajo nivel y túneles; tráfico con paradas; esperas largas; curvas y zonas de montaña; caminos rurales; mala cobertura móvil; Android e iPhone montados de forma realista.

Protocolo: medir una ruta de referencia con un método calibrado; correr varios teléfonos a la vez con inicio y fin manuales; repetir rutas y registrar modelo, SO, clima, obstrucciones, precisión, distancia, batería y temperatura; comparar contra la referencia y entre teléfonos; registrar distancia faltante o sobrante y alertas; probar modo avión; pruebas de batería de una y varias horas; perfilar CPU, RAM y crecimiento del almacenamiento; ajustar el muestreo con evidencia; revisar los umbrales provisionales 3/5/10 % y el piso absoluto con las distribuciones medidas.

Presupuestos a medir: solicitudes de ubicación sin viaje = 0; solicitudes de red durante un viaje offline = 0; sin crecimiento no acotado de memoria; almacenamiento por viaje; CPU promedio y pico; batería por hora; tamaño instalado; tiempo de arranque; sin animación continua ni wakelocks innecesarios.

Criterios de salida: informe de campo versionado; envolvente de error documentada; consumo medido en Android e iOS; sin defectos críticos de caída o pérdida de datos; umbrales validados o explícitamente provisionales.

## FASE 8 — Preparación regulatoria y metrológica

Tareas: obtener revisión legal actual de las Leyes 7969 y 9078, el Decreto 45284 y las resoluciones ARESEP; confirmar el estado de la norma técnica del CTP; consultar por escrito al CTP/ARESEP si una app GPS de un tercero puede ser aprobada o usada como taxímetro y por qué vía; confirmar requisitos de verificación metrológica, control de software, pantalla, precintado, auditoría y actualización de tarifas; confirmar si una solución solo con teléfono puede cumplir las mediciones exigidas; documentar brechas y plan de remediación. **No retires el taxímetro físico oficial de un taxi salvo autorización expresa de las autoridades.**

Criterios de salida: vía legal documentada por escrito; ninguna afirmación de certificación sin respaldo; brechas con issue y responsable; si no existe vía de aprobación, el producto permanece como herramienta informativa de comparación para el consumidor.

## FASE 9 — Preparación de publicación

Tareas: divulgaciones de privacidad y flujos de consentimiento; términos y limitaciones; revisión de accesibilidad; declaraciones de permisos Android/iOS; firma de aplicaciones y canal de lanzamiento seguro; auditoría de dependencias y licencias; política de retención y borrado; política de actualización de tarifas (y de mapas, si aplica); regresión de caídas, recuperación y batería; notas de versión y limitaciones; revisión de cumplimiento de tiendas.

Criterios de salida: compilaciones de lanzamiento con pruebas en verde; estado legal descrito con exactitud; sin dependencia de red en el flujo de viaje; sin secretos en el repositorio; documentación completa.

---

# 12. Estrategia de pruebas

Pirámide de pruebas:
- Pruebas unitarias de dominio: distancia, tarifa, comparación, máquina de estados y cadena hash.
- Pruebas de repositorio: transacciones y migraciones SQLite.
- Pruebas de widgets: estados y flujos.
- Pruebas de integración: permisos GPS y ciclo de vida del viaje.
- Pruebas de plataforma: ubicación en primer plano de Android y segundo plano de iOS.
- Pruebas de campo: exactitud y consumo.

Todo cálculo debe ser determinista y verificable con muestras sintéticas. Las pruebas con hardware GPS **complementan, no reemplazan**, las pruebas unitarias.

Comandos típicos de Flutter (adáptalos al proyecto real y regístralos en el repositorio):

```bash
flutter --version
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test integration_test
flutter build apk --debug
flutter build ios --no-codesign
```

No reportes éxito de una compilación iOS desde un entorno Windows si no fue posible ejecutarla; documenta que las compilaciones iOS exigen macOS y Xcode compatibles.

---

# 13. Comportamiento del agente y protocolo de ejecución

Al inicio de cada tarea:
1. Reformula brevemente la fase y el resultado buscado.
2. Inspecciona el estado del repositorio y la rama actual.
3. Lee este masterprompt y las secciones relevantes del ERS.
4. Lee el código existente antes de proponer reescrituras.
5. Identifica supuestos y bloqueadores.
6. Crea o actualiza el issue o lista de verificación en GitHub si es posible.
7. Implementa el cambio coherente más pequeño.
8. Ejecuta las pruebas relevantes.
9. Revisa el diff buscando secretos, cambios no relacionados, llamadas de red y problemas de licencia.
10. Haz commit solo si se solicita o el flujo del proyecto lo permite; nunca push a `main` sin aprobación.
11. Informa con evidencia, no con optimismo.

Ante un requisito ambiguo: no inventes comportamiento en silencio; registra el supuesto y haz una pregunta concreta si bloquea la implementación; si no, elige el diseño reversible más simple y documéntalo como ADR.

Ante una prueba fallida: diagnostica y corrige la causa; **no borres, debilites ni omitas pruebas solo para poner el CI en verde**; si una prueba de plataforma no puede correr en el entorno, explica exactamente por qué y deja un plan de prueba reproducible.

Ante investigación externa: prefiere fuentes oficiales costarricenses (PGR/SINALEVI, La Gaceta, CTP, MOPT, ARESEP, PRODHAB, Banco Central); registra fecha de publicación, vigencia, versión y URL; distingue ley, reglamento, resolución, propuesta, comunicado y comentario secundario; **un fragmento de buscador nunca basta como verificación legal**.

---

# 14. Definición de terminado (global)

Una función está terminada solo cuando:
- Cumple el requisito del ERS.
- Tiene pruebas unitarias, de widget o de integración acordes a su riesgo.
- Pasa formato y análisis estático.
- Funciona sin Internet si es parte del núcleo.
- No introduce trabajo en segundo plano ni consumo innecesarios.
- Tiene UI accesible y estados de fallo claros.
- Preserva la privacidad y el enfoque local.
- Tiene documentación actualizada.
- No contiene secretos ni activos sin licencia.
- Sus limitaciones son explícitas.
- La evidencia está adjunta al PR o issue.

Un lanzamiento no está listo legalmente solo porque pasen las pruebas de software: la autorización regulatoria y la aceptación metrológica son puertas aparte.

---

# 15. Primera tarea a ejecutar

Comienza **solo con la FASE 0A y la FASE 0B** (en paralelo). No construyas la app completa todavía. Primero:

1. Inspecciona `JDULATE/Maria_Digital`, confirma que es el repositorio correcto e informa su estado actual.
2. Agrega o reconcilia el ERS (v1.1) y este masterprompt.
3. Verifica las fuentes legales vigentes, en especial el estado de la norma técnica del CTP del Decreto 45284 y la respuesta a la consulta del propietario.
4. Extrae la metodología tarifaria vigente de ARESEP (banderazo/primer kilómetro, demora, redondeo) y documenta las reglas de cálculo sin adivinar.
5. Construye y ejecuta el spike GPS en Android e iPhone reales y escribe su informe.
6. Produce los ADR y un informe de la Fase 0.
7. Crea un backlog priorizado para la Fase 1.

Al terminar informa:
- Qué existía.
- Qué se agregó.
- Qué se verificó.
- Qué sigue incierto legal o técnicamente.
- Pruebas e investigación realizadas (con datos medidos del spike).
- Acción siguiente recomendada.

**No implementes la Fase 1 hasta que la Fase 0 tenga una revisión y aprobación explícitas.**
