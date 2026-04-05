// Enum tipado para el estatus — evita errores con strings sueltos
enum EstatusVenta { en_proceso, completado, cancelado }

extension EstatusVentaExtension on EstatusVenta {
  // Convierte el enum a String para guardar en SQLite
  String get value {
    switch (this) {
      case EstatusVenta.en_proceso:
        return 'en_proceso';
      case EstatusVenta.completado:
        return 'completado';
      case EstatusVenta.cancelado:
        return 'cancelado';
    }
  }

  // Etiqueta legible para mostrar en la UI
  String get label {
    switch (this) {
      case EstatusVenta.en_proceso:
        return 'En Proceso';
      case EstatusVenta.completado:
        return 'Completado';
      case EstatusVenta.cancelado:
        return 'Cancelado';
    }
  }

  // Convierte String de SQLite al enum correspondiente
  static EstatusVenta fromString(String value) {
    return EstatusVenta.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EstatusVenta.en_proceso,
    );
  }
}

class Venta {
  final int? id;
  final int clienteId;
  final DateTime fechaRegistro;
  final DateTime fechaEntrega;
  final EstatusVenta estatus;
  final double total;
  final String? notas;

  // Campo extra para mostrar el nombre del cliente en la UI
  // (se llena con un JOIN en el repositorio, no se guarda en DB)
  final String? clienteNombre;

  Venta({
    this.id,
    required this.clienteId,
    required this.fechaRegistro,
    required this.fechaEntrega,
    this.estatus = EstatusVenta.en_proceso,
    this.total = 0,
    this.notas,
    this.clienteNombre,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      // SQLite no tiene tipo Date, guardamos como ISO 8601
      'fecha_registro': fechaRegistro.toIso8601String(),
      'fecha_entrega': fechaEntrega.toIso8601String(),
      'estatus': estatus.value,
      'total': total,
      'notas': notas,
    };
  }

  factory Venta.fromMap(Map<String, dynamic> map) {
    return Venta(
      id: map['id'],
      clienteId: map['cliente_id'],
      fechaRegistro: DateTime.parse(map['fecha_registro']),
      fechaEntrega: DateTime.parse(map['fecha_entrega']),
      estatus: EstatusVentaExtension.fromString(map['estatus']),
      total: map['total'].toDouble(),
      notas: map['notas'],
      clienteNombre: map['cliente_nombre'], // viene del JOIN
    );
  }

  Venta copyWith({
    int? id,
    int? clienteId,
    DateTime? fechaRegistro,
    DateTime? fechaEntrega,
    EstatusVenta? estatus,
    double? total,
    String? notas,
    String? clienteNombre,
  }) {
    return Venta(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      fechaEntrega: fechaEntrega ?? this.fechaEntrega,
      estatus: estatus ?? this.estatus,
      total: total ?? this.total,
      notas: notas ?? this.notas,
      clienteNombre: clienteNombre ?? this.clienteNombre,
    );
  }
}
