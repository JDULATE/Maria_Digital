/// Estados del viaje definidos en `docs/masterprompt.md` sección 10.
///
/// Máquina de estados persistente: un viaje pasa por estos estados y cada
/// transición se registra en la cadena de integridad (Fase 6).
enum TripState {
  /// Sin viaje en curso.
  inactive,
  /// Solicitando permiso de ubicación al usuario.
  requestingPermission,
  /// Listo para iniciar (permiso concedido, GPS disponible).
  ready,
  /// Viaje activo, recolectando muestras GPS.
  active,
  /// GPS degradado (precisión pobre, pocas señales).
  gpsDegraded,
  /// GPS no disponible.
  gpsUnavailable,
  /// Finalizando viaje (congelando resumen).
  finalizing,
  /// Viaje completado, resumen congelado.
  completed,
  /// Recuperado tras cierre inesperado del dispositivo.
  recoveredAfterClose,
  /// Alerta de integridad: la cadena hash no verificó.
  integrityAlert,
}

extension TripStateLabel on TripState {
  String get label {
    switch (this) {
      case TripState.inactive:
        return 'Inactivo';
      case TripState.requestingPermission:
        return 'Solicitando permiso de ubicación';
      case TripState.ready:
        return 'Listo';
      case TripState.active:
        return 'Viaje activo';
      case TripState.gpsDegraded:
        return 'GPS degradado';
      case TripState.gpsUnavailable:
        return 'GPS no disponible';
      case TripState.finalizing:
        return 'Finalizando…';
      case TripState.completed:
        return 'Viaje completado';
      case TripState.recoveredAfterClose:
        return 'Recuperado tras cierre';
      case TripState.integrityAlert:
        return 'Alerta de integridad';
    }
  }

  /// Si el estado permite recolectar muestras GPS.
  bool get allowsSampling {
    switch (this) {
      case TripState.active:
      case TripState.gpsDegraded:
        return true;
      default:
        return false;
    }
  }

  /// Si el estado es final (viaje terminado).
  bool get isFinal {
    switch (this) {
      case TripState.completed:
      case TripState.integrityAlert:
        return true;
      default:
        return false;
    }
  }
}
