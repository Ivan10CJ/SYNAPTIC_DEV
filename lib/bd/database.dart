import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('trabajadores.db');
    // Asegurar que el usuario por defecto existe
    await _ensureDefaultUser(_database!);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      return await openDatabase(
        path, 
        version: 2, 
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
    } catch (e) {
      print('Error inicializando base de datos: $e');
      // En caso de error, crear una base de datos en memoria
      return await openDatabase(
        ':memory:',
        version: 2,
        onCreate: _createDB,
      );
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE trabajadores(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT NOT NULL,
      numero TEXT NOT NULL,
      area TEXT,
      telefono TEXT,
      correo TEXT,
      titulado INTEGER NOT NULL DEFAULT 0,
      activo INTEGER NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE usuarios(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      imagen TEXT
    )
    ''');

    // Insertar usuario por defecto
    await db.insert('usuarios', {
      'username': 'dulce',
      'password': '1234',
      'imagen': null,
    });
    
    print('Usuario "dulce" creado con contraseña "1234"');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Asegurar que el usuario por defecto existe
    await _ensureDefaultUser(db);
  }

  Future _ensureDefaultUser(Database db) async {
    // Verificar si el usuario 'dulce' ya existe
    final results = await db.query(
      'usuarios',
      where: 'username = ?',
      whereArgs: ['dulce'],
      limit: 1,
    );
    
    if (results.isEmpty) {
      // Si no existe, crearlo
      await db.insert('usuarios', {
        'username': 'dulce',
        'password': '1234',
        'imagen': null,
      });
      print('Usuario "dulce" agregado a la base de datos existente');
    } else {
      print('Usuario "dulce" ya existe en la base de datos');
    }
  }

  // Métodos para usuarios
  Future<Map<String, dynamic>?> getUser(String username) async {
    final db = await instance.database;
    final results = await db.query(
      'usuarios',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    return await db.update(
      'usuarios',
      user,
      where: 'username = ?',
      whereArgs: [user['username']],
    );
  }

  // Insertar
  Future<int> insert(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('trabajadores', row);
  }

  // Obtener todos
  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await instance.database;
    return await db.query('trabajadores');
  }

  // Obtener por estado (activo/inactivo)
  Future<List<Map<String, dynamic>>> getByEstado(int activo) async {
    final db = await instance.database;
    return await db.query(
      'trabajadores',
      where: 'activo = ?',
      whereArgs: [activo],
    );
  }

  // Buscar por nombre
  Future<List<Map<String, dynamic>>> search(String query) async {
    final db = await instance.database;
    return await db.query(
      'trabajadores',
      where: 'nombre LIKE ?',
      whereArgs: ['%$query%'],
    );
  }

  // Actualizar
  Future<int> update(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update(
      'trabajadores',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Eliminar
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('trabajadores', where: 'id = ?', whereArgs: [id]);
  }

  // Método para verificar login
  Future<bool> verifyLogin(String username, String password) async {
    final user = await getUser(username);
    return user != null && user['password'] == password;
  }
}
