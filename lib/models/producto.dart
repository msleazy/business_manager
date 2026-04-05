class Producto {
  final int? id;
  final int categoriaId;
  final String nombre;
  final String? descripcion;
  final double precio;
  final String unidad; // pieza, kg, litro, servicio, etc.

  Producto({
    this.id,
    required this.categoriaId,
    required this.nombre,
    this.descripcion,
    required this.precio,
    this.unidad = 'pieza',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoria_id': categoriaId,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'unidad': unidad,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'],
      categoriaId: map['categoria_id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      precio: map['precio'].toDouble(),
      unidad: map['unidad'] ?? 'pieza',
    );
  }

  Producto copyWith({
    int? id,
    int? categoriaId,
    String? nombre,
    String? descripcion,
    double? precio,
    String? unidad,
  }) {
    return Producto(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      unidad: unidad ?? this.unidad,
    );
  }
}
