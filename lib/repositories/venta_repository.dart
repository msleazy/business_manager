import '../database/database_helper.dart';
import '../models/venta.dart';

class VentaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────
  Future<int> insertar(Venta venta) async {
    final db = await _dbHelper.database;
    return await db.insert('ventas', venta.toMap()..remove('id'));
  }

  // ── READ: Todas las ventas con nombre de cliente (JOIN) ──────────
  Future<List<Venta>> obtenerTodas() async {
    final db = await _dbHelper.database;
    // JOIN para traer el nombre del cliente en una sola consulta
    final maps = await db.rawQuery('''
      SELECT 
        v.*,
        c.nombre AS cliente_nombre
      FROM ventas v
      INNER JOIN clientes c ON v.cliente_id = c.id
      ORDER BY v.fecha_entrega ASC
    ''');
    return maps.map((map) => Venta.fromMap(map)).toList();
  }

  // ── READ: Ventas filtradas por estatus ───────────────────────────
  Future<List<Venta>> obtenerPorEstatus(String estatus) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery(
      '''
      SELECT 
        v.*,
        c.nombre AS cliente_nombre
      FROM ventas v
      INNER JOIN clientes c ON v.cliente_id = c.id
      WHERE v.estatus = ?
      ORDER BY v.fecha_entrega ASC
    ''',
      [estatus],
    );
    return maps.map((map) => Venta.fromMap(map)).toList();
  }

  // ── READ: Ventas por fecha de entrega (para el calendario) ───────
  Future<List<Venta>> obtenerPorFecha(DateTime fecha) async {
    final db = await _dbHelper.database;
    // Comparamos solo la parte de la fecha (YYYY-MM-DD)
    final fechaStr = fecha.toIso8601String().substring(0, 10);
    final maps = await db.rawQuery(
      '''
      SELECT 
        v.*,
        c.nombre AS cliente_nombre
      FROM ventas v
      INNER JOIN clientes c ON v.cliente_id = c.id
      WHERE DATE(v.fecha_entrega) = ?
      ORDER BY v.fecha_entrega ASC
    ''',
      [fechaStr],
    );
    return maps.map((map) => Venta.fromMap(map)).toList();
  }

  // ── READ: Ventas próximas a vencer (para notificaciones) ─────────
  Future<List<Venta>> obtenerProximasAVencer() async {
    final db = await _dbHelper.database;
    final hoy = DateTime.now();
    final en2Dias = hoy.add(const Duration(days: 2));
    final maps = await db.rawQuery(
      '''
      SELECT 
        v.*,
        c.nombre AS cliente_nombre
      FROM ventas v
      INNER JOIN clientes c ON v.cliente_id = c.id
      WHERE v.estatus = 'en_proceso'
        AND DATE(v.fecha_entrega) = DATE(?)
    ''',
      [en2Dias.toIso8601String()],
    );
    return maps.map((map) => Venta.fromMap(map)).toList();
  }

  // ── UPDATE ───────────────────────────────────────────────────────
  Future<int> actualizar(Venta venta) async {
    final db = await _dbHelper.database;
    return await db.update(
      'ventas',
      venta.toMap(),
      where: 'id = ?',
      whereArgs: [venta.id],
    );
  }

  // ── UPDATE: Solo el estatus ──────────────────────────────────────
  Future<int> actualizarEstatus(int id, String estatus) async {
    final db = await _dbHelper.database;
    return await db.update(
      'ventas',
      {'estatus': estatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    // CASCADE eliminará los detalles asociados automáticamente
    return await db.delete('ventas', where: 'id = ?', whereArgs: [id]);
  }
}
