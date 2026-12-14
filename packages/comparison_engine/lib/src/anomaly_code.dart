/// Códigos de anomalía y calidad. Las descripciones son neutrales: describen
/// una observación técnica, nunca acusan. Una anomalía es motivo de revisión,
/// no prueba de fraude.
enum AnomalyCode {
  saltoGps('Se observó un salto grande de posición entre dos muestras.'),
  velocidadImplicitaImposible(
      'La velocidad implícita entre muestras fue físicamente improbable.'),
  retrocesoDeTiempo('Las marcas de tiempo de las muestras retrocedieron.'),
  precisionPobre('La precisión horizontal reportada fue baja.'),
  cambioBruscoDePrecision(
      'La precisión reportada cambió bruscamente entre muestras.'),
  vacioLargo('Hubo un vacío largo sin muestras de ubicación.'),
  coordenadasRepetidas('Se repitieron coordenadas idénticas de forma inusual.'),
  metadatosInconsistentes('Los metadatos de las muestras son inconsistentes.'),
  ubicacionSimuladaReportada(
      'La plataforma reportó ubicación simulada en al menos una muestra. '
      'Es una señal de la plataforma, no una prueba; un dispositivo con root '
      'o jailbreak puede ocultarla.'),
  integridadFallida(
      'La verificación local de integridad de los datos no coincidió. '
      'Es motivo de revisión, no prueba de manipulación.'),
  integridadDispositivoNoDisponible(
      'La señal de integridad del dispositivo no está disponible.');

  const AnomalyCode(this.description);

  /// Descripción neutral en español.
  final String description;

  /// Aviso estándar que acompaña a cualquier anomalía mostrada.
  static const String reviewNotice =
      'Una anomalía es motivo de revisión, no prueba de fraude. Un '
      'dispositivo con root o jailbreak puede evadir las verificaciones '
      'locales.';
}
