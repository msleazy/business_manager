import '../database/database_helper.dart';
import '../models/detalle_venta.dart';

class DetalleVentaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────
  Future<int> insertar(DetalleVenta detalle) async {
    final db = await _dbHelper.database;
    return await db.insert('detalle_venta', detalle.toMap()..remove('id'));
  }

  // ── CREATE: Insertar múltiples detalles de una vez ───────────────
  Future<void> insertarLote(List<DetalleVenta> detalles) async {
    final db = await _dbHelper.database;
    // Usamos Batch para insertar todos los detalles en una transacción
    final batch = db.batch();
    for (final detalle in detalles) {
      batch.insert('detalle_venta', detalle.toMap()..remove('id'));
    }
    await batch.commit(noResult: true);
  }

  // ── READ: Detalles de una venta con nombre de producto (JOIN) ────
  Future<List<DetalleVenta>> obtenerPorVenta(int ventaId) async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery(
      '''
      SELECT 
        dv.*,
        p.nombre  AS producto_nombre,
        p.unidad  AS producto_unidad
      FROM detalle_venta dv
      INNER JOIN productos p ON dv.producto_id = p.id
      WHERE dv.venta_id = ?
    ''',
      [ventaId],
    );
    return maps.map((map) => DetalleVenta.fromMap(map)).toList();
  }

  // ── DELETE: Eliminar todos los detalles de una venta ─────────────
  Future<int> eliminarPorVenta(int ventaId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'detalle_venta',
      where: 'venta_id = ?',
      whereArgs: [ventaId],
    );
  }
}
