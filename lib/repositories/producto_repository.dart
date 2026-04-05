import '../database/database_helper.dart';
import '../models/producto.dart';

class ProductoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────
  Future<int> insertar(Producto producto) async {
    final db = await _dbHelper.database;
    return await db.insert('productos', producto.toMap()..remove('id'));
  }

  // ── READ: Todos los productos de una categoría ───────────────────
  Future<List<Producto>> obtenerPorCategoria(int categoriaId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'productos',
      where: 'categoria_id = ?',
      whereArgs: [categoriaId],
      orderBy: 'nombre ASC',
    );
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  // ── READ: Todos los productos ────────────────────────────────────
  Future<List<Producto>> obtenerTodos() async {
    final db = await _dbHelper.database;
    final maps = await db.query('productos', orderBy: 'nombre ASC');
    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  // ── READ: Un producto por ID ─────────────────────────────────────
  Future<Producto?> obtenerPorId(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Producto.fromMap(maps.first);
  }

  // ── UPDATE ───────────────────────────────────────────────────────
  Future<int> actualizar(Producto producto) async {
    final db = await _dbHelper.database;
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }
}
