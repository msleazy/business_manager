class DetalleVenta {
  final int? id;
  final int ventaId;
  final int productoId;
  final double cantidad;
  final double precioUnitario;
  final double subtotal;

  // Campos extra para mostrar en UI (vienen de JOINs)
  final String? productoNombre;
  final String? productoUnidad;

  DetalleVenta({
    this.id,
    required this.ventaId,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
    this.productoNombre,
    this.productoUnidad,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'venta_id': ventaId,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
    };
  }

  factory DetalleVenta.fromMap(Map<String, dynamic> map) {
    return DetalleVenta(
      id: map['id'],
      ventaId: map['venta_id'],
      productoId: map['producto_id'],
      cantidad: map['cantidad'].toDouble(),
      precioUnitario: map['precio_unitario'].toDouble(),
      subtotal: map['subtotal'].toDouble(),
      productoNombre: map['producto_nombre'],
      productoUnidad: map['producto_unidad'],
    );
  }

  DetalleVenta copyWith({
    int? id,
    int? ventaId,
    int? productoId,
    double? cantidad,
    double? precioUnitario,
    double? subtotal,
    String? productoNombre,
    String? productoUnidad,
  }) {
    return DetalleVenta(
      id: id ?? this.id,
      ventaId: ventaId ?? this.ventaId,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      subtotal: subtotal ?? this.subtotal,
      productoNombre: productoNombre ?? this.productoNombre,
      productoUnidad: productoUnidad ?? this.productoUnidad,
    );
  }
}
