import 'dart:io';

import 'package:path/path.dart';
import 'package:simonbolivar/data/user_dto.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  // =============================
  // GET DATABASE
  // =============================
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // =============================
  // INIT DATABASE
  // =============================
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'guardia.db');

    print('🗄️ === INICIANDO BASE DE DATOS ===');
    print('🗄️ Ruta: $path');

    final file = File(path);
    if (await file.exists()) {
      print('🗄️ Archivo BD existe | Tamaño: ${await file.length()} bytes');
    } else {
      print('🗄️ Archivo BD no existe, se creará');
    }

    return await openDatabase(
      path,
      version: 9,
      onCreate: (db, version) async {
        print('🗄️ onCreate → creando tabla users');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre_completo TEXT NOT NULL,
            rango TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');

        print('✅ Tabla users creada');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        print('🔄 onUpgrade: $oldVersion → $newVersion');

        if (oldVersion < 9) {
          print('⚠️ Eliminando tabla users antigua');
          await db.execute('DROP TABLE IF EXISTS users');

          print('🆕 Creando tabla users nueva');
          await db.execute('''
            CREATE TABLE users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nombre_completo TEXT NOT NULL,
              rango TEXT NOT NULL,
              password TEXT NOT NULL
            )
          ''');

          print('✅ Migración completada');
        }
      },
      onOpen: (db) {
        print('🗄️ Base de datos abierta correctamente');
      },
    );
  }

  // =============================
  // BORRAR BASE DE DATOS (DEBUG)
  // =============================
  Future<void> borrarBaseDatos() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'guardia.db');

    _database = null;

    try {
      await deleteDatabase(path);
      print('🗑️ Base de datos eliminada');
    } catch (e) {
      print('❌ Error eliminando BD: $e');
    }
  }
}

/// =======================================================
/// EXTENSION → CONSULTAS DE USUARIOS (SGI / OGI)
/// =======================================================
extension UsuariosQueries on DatabaseHelper {
  /// Obtiene usuarios filtrados por rango (SGI u OGI)
  Future<List<UserDto>> getUsuariosPorRango(String rango) async {
    final db = await database;

    print('🔍 Buscando usuarios con rango: $rango');

    final result = await db.query(
      'users',
      where: 'rango = ?',
      whereArgs: [rango],
      orderBy: 'nombre_completo ASC',
    );

    print('👥 Encontrados ${result.length} usuarios ($rango)');

    return result.map((e) => UserDto.fromMap(e)).toList();
  }
}
