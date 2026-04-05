class Categoria {
  final int? id;
  final String nombre;
  final String? descripcion;
  final String icono;
  final int color; // Guardamos el color como entero (0xFFRRGGBB)

  Categoria({
    this.id,
    required this.nombre,
    this.descripcion,
    this.icono = 'category',
    this.color = 0xFF6200EE,
  });

  // Convierte el objeto a Map para insertar en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'icono': icono,
      'color': color,
    };
  }

  // Crea un objeto Categoria desde un Map de SQLite
  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      icono: map['icono'] ?? 'category',
      color: map['color'] ?? 0xFF6200EE,
    );
  }

  // Crea una copia con campos modificados (útil para edición)
  Categoria copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    String? icono,
    int? color,
  }) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      icono: icono ?? this.icono,
      color: color ?? this.color,
    );
  }
}
