import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/categoria.dart';

class CategoriaRepository {
  // Obtenemos la instancia Singleton de la DB
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── CREATE ───────────────────────────────────────────────────────
  Future<int> insertar(Categoria categoria) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'categorias',
      categoria.toMap()..remove('id'), // No insertamos el id (AUTOINCREMENT)
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // ── READ: Todas las categorías ───────────────────────────────────
  Future<List<Categoria>> obtenerTodas() async {
    final db = await _dbHelper.database;
    final maps = await db.query('categorias', orderBy: 'nombre ASC');
    return maps.map((map) => Categoria.fromMap(map)).toList();
  }

  // ── READ: Una categoría por ID ───────────────────────────────────
  Future<Categoria?> obtenerPorId(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'categorias',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Categoria.fromMap(maps.first);
  }

  // ── UPDATE ───────────────────────────────────────────────────────
  Future<int> actualizar(Categoria categoria) async {
    final db = await _dbHelper.database;
    return await db.update(
      'categorias',
      categoria.toMap(),
      where: 'id = ?',
      whereArgs: [categoria.id],
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    // ON DELETE CASCADE eliminará los productos asociados
    return await db.delete('categorias', where: 'id = ?', whereArgs: [id]);
  }
}
