import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Patrón Singleton: solo existe UNA instancia de la DB en toda la app
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  // Getter que inicializa la DB si aún no existe
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Ruta donde SQLite guarda el archivo .db en Android
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'business_manager.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      // Activa claves foráneas (integridad referencial)
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // Se ejecuta solo la primera vez que se crea la DB
  Future<void> _onCreate(Database db, int version) async {
    // Usamos un Batch para ejecutar todos los CREATE TABLE de una vez
    final batch = db.batch();

    // ── TABLA: categorias ──────────────────────────────────────────
    batch.execute('''
      CREATE TABLE categorias (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre      TEXT    NOT NULL UNIQUE,
        descripcion TEXT,
        icono       TEXT    NOT NULL DEFAULT 'category',
        color       INTEGER NOT NULL DEFAULT 0xFF6200EE
      )
    ''');

    // ── TABLA: productos ───────────────────────────────────────────
    batch.execute('''
      CREATE TABLE productos (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        categoria_id INTEGER NOT NULL,
        nombre       TEXT    NOT NULL,
        descripcion  TEXT,
        precio       REAL    NOT NULL CHECK(precio >= 0),
        unidad       TEXT    NOT NULL DEFAULT 'pieza',
        FOREIGN KEY (categoria_id) 
          REFERENCES categorias(id) 
          ON DELETE CASCADE
      )
    ''');

    // ── TABLA: clientes ────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE clientes (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre    TEXT NOT NULL,
        telefono  TEXT,
        email     TEXT,
        direccion TEXT
      )
    ''');

    // ── TABLA: ventas ──────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE ventas (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente_id      INTEGER NOT NULL,
        fecha_registro  TEXT    NOT NULL,
        fecha_entrega   TEXT    NOT NULL,
        estatus         TEXT    NOT NULL DEFAULT 'en_proceso'
                        CHECK(estatus IN ('en_proceso','completado','cancelado')),
        total           REAL    NOT NULL DEFAULT 0,
        notas           TEXT,
        FOREIGN KEY (cliente_id) 
          REFERENCES clientes(id) 
          ON DELETE RESTRICT
      )
    ''');

    // ── TABLA: detalle_venta ───────────────────────────────────────
    batch.execute('''
      CREATE TABLE detalle_venta (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        venta_id        INTEGER NOT NULL,
        producto_id     INTEGER NOT NULL,
        cantidad        REAL    NOT NULL CHECK(cantidad > 0),
        precio_unitario REAL    NOT NULL CHECK(precio_unitario >= 0),
        subtotal        REAL    NOT NULL,
        FOREIGN KEY (venta_id) 
          REFERENCES ventas(id) 
          ON DELETE CASCADE,
        FOREIGN KEY (producto_id) 
          REFERENCES productos(id) 
          ON DELETE RESTRICT
      )
    ''');

    await batch.commit(noResult: true);
  }
}
