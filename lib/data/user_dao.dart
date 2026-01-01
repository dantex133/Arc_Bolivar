// lib/data/user_dao.dart

import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'user_dto.dart';

class UserDao {
  /// Insertar nuevo usuario (registro)
  Future<int> insertUser(UserDto user) async {
    try {
      final db = await DatabaseHelper.instance.database;
      print('➕ insertUser: Insertando usuario ${user.nombreCompleto}');
      final mapa = user.toMap();
      print('➕ Datos a insertar: $mapa');

      final id = await db.insert(
        'users',
        mapa,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      print('✅ Usuario insertado con ID: $id');
      return id;
    } catch (e) {
      print('❌ Error en insertUser: $e');
      rethrow;
    }
  }

  /// Verificar si ya existe un usuario con mismo nombre y rango
  Future<bool> existeUsuario(String nombreCompleto, String rango) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'users',
        where: 'nombre_completo = ? AND rango = ?',
        whereArgs: [nombreCompleto, rango],
        limit: 1,
      );
      print(
        '🔍 existeUsuario: $nombreCompleto ($rango) - Resultado: ${result.isNotEmpty}',
      );
      return result.isNotEmpty;
    } catch (e) {
      print('❌ Error en existeUsuario: $e');
      return false;
    }
  }

  /// 🔑 LOGIN REAL
  Future<UserDto?> login(
    String nombreCompleto,
    String rango,
    String passwordHash,
  ) async {
    try {
      print('🔐 login intento: $nombreCompleto ($rango)');
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        'users',
        where: 'nombre_completo = ? AND rango = ? AND password = ?',
        whereArgs: [nombreCompleto, rango, passwordHash],
        limit: 1,
      );

      print('🔐 login resultado: ${result.length} usuarios encontrados');
      if (result.isNotEmpty) {
        return UserDto.fromMap(result.first);
      }
      return null;
    } catch (e) {
      print('❌ Error en login: $e');
      return null;
    }
  }

  /// 📋 Obtener todos los usuarios (para dropdown del login)
  Future<List<UserDto>> getAllUsers() async {
    try {
      final db = await DatabaseHelper.instance.database;
      print('📊 getAllUsers: Conectando a BD...');

      // Verificar si la tabla existe
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='users'",
      );
      print('📊 Tabla users existe: ${tables.isNotEmpty}');

      if (!tables.isNotEmpty) {
        print('⚠️ La tabla users no existe, creándola...');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre_completo TEXT NOT NULL,
            rango TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');
      }

      final result = await db.query('users', orderBy: 'rango, nombre_completo');

      print('📊 Número de usuarios encontrados: ${result.length}');

      if (result.isNotEmpty) {
        print('📊 Primer registro crudo: ${result.first}');
        print('📊 Columnas del primer registro: ${result.first.keys}');
      }

      final usuarios = result.map((e) {
        print('🔄 Mapeando: $e');
        return UserDto.fromMap(e);
      }).toList();

      print('📊 Usuarios mapeados: ${usuarios.length}');
      for (var i = 0; i < usuarios.length; i++) {
        print(
          '  👤 ${i + 1}. ${usuarios[i].nombreConRango} (ID: ${usuarios[i].id})',
        );
      }

      return usuarios;
    } catch (e) {
      print('❌ Error en getAllUsers: $e');
      print('❌ Stack trace: ${e.toString()}');
      return [];
    }
  }

  /// 🗑 Eliminar usuario
  Future<int> deleteUser(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final resultado = await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
      print('🗑️ Usuario $id eliminado: $resultado filas afectadas');
      return resultado;
    } catch (e) {
      print('❌ Error en deleteUser: $e');
      return 0;
    }
  }

  /// 🔧 DEBUG: Método para ver toda la información de la base de datos
  Future<void> debugCompleto() async {
    print('\n🔧 === DEBUG COMPLETO DE BASE DE DATOS ===');
    try {
      final db = await DatabaseHelper.instance.database;

      // 1. Ver todas las tablas
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'",
      );
      print('📋 Tablas en la base de datos:');
      for (var table in tables) {
        print('  - ${table['name']}');
      }

      // 2. Ver estructura de tabla users
      final structure = await db.rawQuery("PRAGMA table_info(users)");
      print('📋 Estructura de tabla users:');
      for (var col in structure) {
        print(
          '  ${col['cid']}. ${col['name']} - ${col['type']} (notnull: ${col['notnull']})',
        );
      }

      // 3. Contar registros
      final countResult = await db.rawQuery(
        "SELECT COUNT(*) as count FROM users",
      );
      final count = countResult.first['count'] as int? ?? 0;
      print('📋 Total de registros en users: $count');

      // 4. Mostrar todos los registros con todas las columnas
      final allRows = await db.query('users');
      print('📋 Registros completos:');
      for (var row in allRows) {
        print(
          '  👤 ID: ${row['id']}, Nombre: "${row['nombre_completo']}", Rango: "${row['rango']}", Password: "${row['password']?.toString().substring(0, 20)}..."',
        );
      }

      // 5. Ver versión de la base de datos
      final version = await db.rawQuery("PRAGMA user_version");
      print('📋 Versión de la BD: ${version.first['user_version']}');
    } catch (e) {
      print('❌ Error en debugCompleto: $e');
    }
    print('🔧 === FIN DEBUG ===\n');
  }

  /// 🔄 Crear usuarios de ejemplo si no hay ninguno
  Future<void> crearUsuariosDeEjemplo() async {
    try {
      final usuarios = await getAllUsers();
      if (usuarios.isEmpty) {
        print('➕ Creando usuarios de ejemplo...');

        final usuariosEjemplo = [
          UserDto(
            nombreCompleto: "Juan Pérez",
            rango: "SG",
            password:
                "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4", // 1234
          ),
          UserDto(
            nombreCompleto: "Carlos López",
            rango: "SGI",
            password:
                "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4", // 1234
          ),
          UserDto(
            nombreCompleto: "María García",
            rango: "OGI",
            password:
                "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4", // 1234
          ),
        ];

        for (var usuario in usuariosEjemplo) {
          await insertUser(usuario);
        }

        print('✅ Usuarios de ejemplo creados');
      } else {
        print('✅ Ya existen ${usuarios.length} usuarios');
      }
    } catch (e) {
      print('❌ Error creando usuarios de ejemplo: $e');
    }
  }
}
