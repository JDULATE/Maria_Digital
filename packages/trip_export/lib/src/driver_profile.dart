/// Perfil local opcional del conductor. El modo invitado es `null` (sin perfil).
///
/// Todos los datos permanecen en el dispositivo; sin login ni backend.
class DriverProfile {
  final String? name;
  final String? plate;
  final String tariffCategory;
  final String? vehicleMake;
  final String? vehicleModel;
  final int? vehicleYear;

  /// Crea un perfil; lanza [ArgumentError] si es inválido.
  DriverProfile({
    this.name,
    this.plate,
    required this.tariffCategory,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleYear,
  }) {
    final errors = validate();
    if (errors.isNotEmpty) throw ArgumentError(errors.join('; '));
  }

  /// Valida campos; lista vacía = válido.
  List<String> validate() {
    final e = <String>[];
    if (tariffCategory.trim().isEmpty) e.add('categoría tarifaria requerida');
    if (name != null && name!.trim().isEmpty) e.add('nombre vacío');
    if (name != null && name!.length > 80) e.add('nombre demasiado largo');
    if (plate != null) {
      if (!RegExp(r'^[A-Z0-9-]{3,10}$').hasMatch(plate!)) {
        e.add('placa inválida (3-10 caracteres A-Z, 0-9, guion)');
      }
    }
    if (vehicleYear != null && (vehicleYear! < 1950 || vehicleYear! > 2100)) {
      e.add('año de vehículo fuera de rango');
    }
    return e;
  }

  /// Copia con cambios. Para borrar un campo opcional use los flags `clear*`.
  DriverProfile copyWith({
    String? name,
    String? plate,
    String? tariffCategory,
    String? vehicleMake,
    String? vehicleModel,
    int? vehicleYear,
    bool clearName = false,
    bool clearPlate = false,
    bool clearVehicleMake = false,
    bool clearVehicleModel = false,
    bool clearVehicleYear = false,
  }) {
    return DriverProfile(
      name: clearName ? null : (name ?? this.name),
      plate: clearPlate ? null : (plate ?? this.plate),
      tariffCategory: tariffCategory ?? this.tariffCategory,
      vehicleMake: clearVehicleMake ? null : (vehicleMake ?? this.vehicleMake),
      vehicleModel:
          clearVehicleModel ? null : (vehicleModel ?? this.vehicleModel),
      vehicleYear: clearVehicleYear ? null : (vehicleYear ?? this.vehicleYear),
    );
  }

  Map<String, Object?> toMap() => {
        'name': name,
        'plate': plate,
        'tariff_category': tariffCategory,
        'vehicle_make': vehicleMake,
        'vehicle_model': vehicleModel,
        'vehicle_year': vehicleYear,
      };

  @override
  bool operator ==(Object other) =>
      other is DriverProfile &&
      other.name == name &&
      other.plate == plate &&
      other.tariffCategory == tariffCategory &&
      other.vehicleMake == vehicleMake &&
      other.vehicleModel == vehicleModel &&
      other.vehicleYear == vehicleYear;

  @override
  int get hashCode => Object.hash(
        name,
        plate,
        tariffCategory,
        vehicleMake,
        vehicleModel,
        vehicleYear,
      );
}
