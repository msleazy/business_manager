import '../database/database_helper.dart';
import '../models/cliente.dart';

class ClienteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────
  Future<int> insertar(Cliente cliente) async {
    final db = await _dbHelper.database;
    return await db.insert('clientes', cliente.toMap()..remove('id'));
  }

  // ── READ: Todos los clientes ─────────────────────────────────────
  Future<List<Cliente>> obtenerTodos() async {
    final db = await _dbHelper.database;
    final maps = await db.query('clientes', orderBy: 'nombre ASC');
    return maps.map((map) => Cliente.fromMap(map)).toList();
  }

  // ── READ: Un cliente por ID ──────────────────────────────────────
  Future<Cliente?> obtenerPorId(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'clientes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Cliente.fromMap(maps.first);
  }

  // ── READ: Buscar clientes por nombre ─────────────────────────────
  Future<List<Cliente>> buscarPorNombre(String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'clientes',
      where: 'nombre LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'nombre ASC',
    );
    return maps.map((map) => Cliente.fromMap(map)).toList();
  }

  // ── UPDATE ───────────────────────────────────────────────────────
  Future<int> actualizar(Cliente cliente) async {
    final db = await _dbHelper.database;
    return await db.update(
      'clientes',
      cliente.toMap(),
      where: 'id = ?',
      whereArgs: [cliente.id],
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    // RESTRICT: fallará si el cliente tiene ventas asociadas
    return await db.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }
}
