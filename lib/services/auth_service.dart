import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'excel_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static Database? _database;
  static SharedPreferences? _prefs;

  // Inicializar el servicio
  Future<void> init() async {
    try {
      if (kIsWeb) {
        // Para web, usar SharedPreferences
        _prefs = await SharedPreferences.getInstance();
        await _initWebData();
        print('AuthService inicializado para web');
      } else {
        // Para móvil, usar SQLite
        await _initMobileDatabase();
        print('AuthService inicializado para móvil');
      }
    } catch (e) {
      print('Error inicializando AuthService: $e');
      // Fallback: crear datos básicos en memoria
      await _initWebData();
    }
  }

  // Inicializar datos para web usando SharedPreferences
  Future<void> _initWebData() async {
    if (_prefs != null) {
      // Verificar si ya existe el usuario
      final userExists = _prefs!.getBool('user_dulce_exists') ?? false;
      if (!userExists) {
        // Crear usuario por defecto
        await _prefs!.setString('user_dulce_username', 'dulce');
        await _prefs!.setString('user_dulce_password', '1234');
        await _prefs!.setBool('user_dulce_exists', true);
        print('Usuario "dulce" creado en SharedPreferences');
      } else {
        print('Usuario "dulce" ya existe en SharedPreferences');
      }
    }
  }

  // Inicializar base de datos para móvil
  Future<void> _initMobileDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'trabajadores.db');

      _database = await openDatabase(
        path,
        version: 2,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
      
      // Asegurar que el usuario por defecto existe
      await _ensureDefaultUser();
    } catch (e) {
      print('Error inicializando base de datos móvil: $e');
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
    
    print('Usuario "dulce" creado en SQLite');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    await _ensureDefaultUser();
  }

  Future _ensureDefaultUser() async {
    if (_database != null) {
      final results = await _database!.query(
        'usuarios',
        where: 'username = ?',
        whereArgs: ['dulce'],
        limit: 1,
      );
      
      if (results.isEmpty) {
        await _database!.insert('usuarios', {
          'username': 'dulce',
          'password': '1234',
          'imagen': null,
        });
        print('Usuario "dulce" agregado a la base de datos existente');
      }
    }
  }

  // Verificar login
  Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      if (kIsWeb) {
        return await _loginWeb(username, password);
      } else {
        return await _loginMobile(username, password);
      }
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }

  // Login para web
  Future<Map<String, dynamic>?> _loginWeb(String username, String password) async {
    if (_prefs == null) return null;
    
    final storedUsername = _prefs!.getString('user_dulce_username');
    final storedPassword = _prefs!.getString('user_dulce_password');
    
    if (storedUsername == username && storedPassword == password) {
      return {
        'id': 1,
        'username': username,
        'password': password,
        'imagen': null,
      };
    }
    
    return null;
  }

  // Login para móvil
  Future<Map<String, dynamic>?> _loginMobile(String username, String password) async {
    if (_database == null) return null;
    
    final results = await _database!.query(
      'usuarios',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    
    if (results.isNotEmpty && results.first['password'] == password) {
      return results.first;
    }
    
    return null;
  }

  // Obtener todos los trabajadores
  Future<List<Map<String, dynamic>>> getAllTrabajadores() async {
    if (kIsWeb) {
      return await _getTrabajadoresWeb();
    } else {
      return await _getTrabajadoresMobile();
    }
  }

  Future<List<Map<String, dynamic>>> _getTrabajadoresWeb() async {
    // Para web, usar SharedPreferences para almacenar trabajadores
    if (_prefs == null) return [];
    
    final trabajadoresJson = _prefs!.getString('trabajadores') ?? '[]';
    try {
      // Parsear JSON de trabajadores
      final List<dynamic> trabajadoresList = jsonDecode(trabajadoresJson);
      return trabajadoresList.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error parseando trabajadores: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getTrabajadoresMobile() async {
    if (_database == null) return [];
    return await _database!.query('trabajadores');
  }

  // Insertar trabajador
  Future<int> insertTrabajador(Map<String, dynamic> trabajador) async {
    if (kIsWeb) {
      return await _insertTrabajadorWeb(trabajador);
    } else {
      return await _insertTrabajadorMobile(trabajador);
    }
  }

  Future<int> _insertTrabajadorWeb(Map<String, dynamic> trabajador) async {
    if (_prefs == null) return 0;
    
    try {
      // Obtener trabajadores existentes
      final trabajadores = await _getTrabajadoresWeb();
      
      // Generar nuevo ID
      final newId = trabajadores.isEmpty ? 1 : (trabajadores.map((t) => t['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      
      // Agregar nuevo trabajador
      trabajador['id'] = newId;
      trabajadores.add(trabajador);
      
      // Guardar en SharedPreferences
      await _prefs!.setString('trabajadores', jsonEncode(trabajadores));
      
      return newId;
    } catch (e) {
      print('Error insertando trabajador en web: $e');
      return 0;
    }
  }

  Future<int> _insertTrabajadorMobile(Map<String, dynamic> trabajador) async {
    if (_database == null) return 0;
    return await _database!.insert('trabajadores', trabajador);
  }

  // Actualizar trabajador
  Future<int> updateTrabajador(Map<String, dynamic> trabajador) async {
    if (kIsWeb) {
      return await _updateTrabajadorWeb(trabajador);
    } else {
      return await _updateTrabajadorMobile(trabajador);
    }
  }

  Future<int> _updateTrabajadorWeb(Map<String, dynamic> trabajador) async {
    if (_prefs == null) return 0;
    
    try {
      // Obtener trabajadores existentes
      final trabajadores = await _getTrabajadoresWeb();
      
      // Buscar y actualizar trabajador
      final index = trabajadores.indexWhere((t) => t['id'] == trabajador['id']);
      if (index != -1) {
        trabajadores[index] = trabajador;
        
        // Guardar en SharedPreferences
        await _prefs!.setString('trabajadores', jsonEncode(trabajadores));
        return 1;
      }
      
      return 0;
    } catch (e) {
      print('Error actualizando trabajador en web: $e');
      return 0;
    }
  }

  Future<int> _updateTrabajadorMobile(Map<String, dynamic> trabajador) async {
    if (_database == null) return 0;
    int id = trabajador['id'];
    return await _database!.update(
      'trabajadores',
      trabajador,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Actualizar solo el estado de un trabajador
  Future<int> updateTrabajadorEstado(int id, int activo) async {
    if (kIsWeb) {
      return await _updateTrabajadorEstadoWeb(id, activo);
    } else {
      return await _updateTrabajadorEstadoMobile(id, activo);
    }
  }

  Future<int> _updateTrabajadorEstadoWeb(int id, int activo) async {
    if (_prefs == null) return 0;

    try {
      final trabajadores = await _getTrabajadoresWeb();
      final index = trabajadores.indexWhere((t) => t['id'] == id);
      if (index != -1) {
        trabajadores[index]['activo'] = activo;
        await _prefs!.setString('trabajadores', jsonEncode(trabajadores));
        return 1;
      }
      return 0;
    } catch (e) {
      print('Error actualizando estado en web: $e');
      return 0;
    }
  }

  Future<int> _updateTrabajadorEstadoMobile(int id, int activo) async {
    if (_database == null) return 0;
    return await _database!.update(
      'trabajadores',
      {'activo': activo},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Eliminar trabajador
  Future<int> deleteTrabajador(int id) async {
    if (kIsWeb) {
      return await _deleteTrabajadorWeb(id);
    } else {
      return await _deleteTrabajadorMobile(id);
    }
  }

  Future<int> _deleteTrabajadorWeb(int id) async {
    if (_prefs == null) return 0;
    
    try {
      // Obtener trabajadores existentes
      final trabajadores = await _getTrabajadoresWeb();
      
      // Buscar y eliminar trabajador
      final index = trabajadores.indexWhere((t) => t['id'] == id);
      if (index != -1) {
        trabajadores.removeAt(index);
        
        // Guardar en SharedPreferences
        await _prefs!.setString('trabajadores', jsonEncode(trabajadores));
        return 1;
      }
      
      return 0;
    } catch (e) {
      print('Error eliminando trabajador en web: $e');
      return 0;
    }
  }

  Future<int> _deleteTrabajadorMobile(int id) async {
    if (_database == null) return 0;
    return await _database!.delete('trabajadores', where: 'id = ?', whereArgs: [id]);
  }

  // Obtener trabajadores por estado (activo/inactivo)
  Future<List<Map<String, dynamic>>> getTrabajadoresByEstado(int activo) async {
    if (kIsWeb) {
      return await _getTrabajadoresByEstadoWeb(activo);
    } else {
      return await _getTrabajadoresByEstadoMobile(activo);
    }
  }

  Future<List<Map<String, dynamic>>> _getTrabajadoresByEstadoWeb(int activo) async {
    final trabajadores = await _getTrabajadoresWeb();
    return trabajadores.where((t) => t['activo'] == activo).toList();
  }

  Future<List<Map<String, dynamic>>> _getTrabajadoresByEstadoMobile(int activo) async {
    if (_database == null) return [];
    return await _database!.query(
      'trabajadores',
      where: 'activo = ?',
      whereArgs: [activo],
    );
  }

  // Buscar trabajadores por nombre
  Future<List<Map<String, dynamic>>> searchTrabajadores(String query) async {
    if (kIsWeb) {
      return await _searchTrabajadoresWeb(query);
    } else {
      return await _searchTrabajadoresMobile(query);
    }
  }

  Future<List<Map<String, dynamic>>> _searchTrabajadoresWeb(String query) async {
    final trabajadores = await _getTrabajadoresWeb();
    return trabajadores.where((t) => 
      (t['nombre'] as String).toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<List<Map<String, dynamic>>> _searchTrabajadoresMobile(String query) async {
    if (_database == null) return [];
    return await _database!.query(
      'trabajadores',
      where: 'nombre LIKE ?',
      whereArgs: ['%$query%'],
    );
  }

  // Actualizar usuario
  Future<int> updateUser(Map<String, dynamic> user) async {
    if (kIsWeb) {
      return await _updateUserWeb(user);
    } else {
      return await _updateUserMobile(user);
    }
  }

  Future<int> _updateUserWeb(Map<String, dynamic> user) async {
    if (_prefs == null) return 0;
    
    try {
      await _prefs!.setString('user_dulce_username', user['username']);
      await _prefs!.setString('user_dulce_password', user['password']);
      if (user['imagen'] != null) {
        await _prefs!.setString('user_dulce_imagen', user['imagen']);
      }
      return 1;
    } catch (e) {
      print('Error actualizando usuario en web: $e');
      return 0;
    }
  }

  Future<int> _updateUserMobile(Map<String, dynamic> user) async {
    if (_database == null) return 0;
    return await _database!.update(
      'usuarios',
      user,
      where: 'username = ?',
      whereArgs: [user['username']],
    );
  }

  // Funciones de Excel
  Future<String?> exportToExcel() async {
    final trabajadores = await getAllTrabajadores();
    return await ExcelService().exportToExcel(trabajadores);
  }

  Future<List<Map<String, dynamic>>> importFromExcel() async {
    final trabajadores = await ExcelService().importFromExcel();
    
    // Insertar trabajadores importados
    for (final trabajador in trabajadores) {
      await insertTrabajador(trabajador);
    }
    
    return trabajadores;
  }

  Future<String?> createExcelTemplate() async {
    return await ExcelService().createTemplate();
  }

  // Cerrar sesión
  Future<void> logout() async {
    if (kIsWeb) {
      await _logoutWeb();
    } else {
      await _logoutMobile();
    }
  }

  Future<void> _logoutWeb() async {
    if (_prefs != null) {
      await _prefs!.remove('current_user');
      await _prefs!.remove('is_logged_in');
    }
  }

  Future<void> _logoutMobile() async {
    // Para móvil, simplemente limpiamos la sesión actual
    // La base de datos permanece intacta
    print('Sesión cerrada en móvil');
  }
}
