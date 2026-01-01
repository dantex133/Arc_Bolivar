// lib/data/user_dto.dart

class UserDto {
  final int? id;
  final String nombreCompleto;
  final String rango;
  final String password;

  UserDto({
    this.id,
    required this.nombreCompleto,
    required this.rango,
    required this.password,
  });

  factory UserDto.fromMap(Map<String, dynamic> map) {
    print('🔄 UserDto.fromMap recibiendo: $map');
    print('🔄 Keys disponibles: ${map.keys}');

    // Extraer valores con múltiples intentos
    final id = map['id'] as int?;

    final nombreCompleto =
        map['nombre_completo']?.toString() ??
        map['nombreCompleto']?.toString() ??
        map['nombre']?.toString() ??
        '';

    final rango = map['rango']?.toString() ?? map['Rango']?.toString() ?? 'SG';

    final password =
        map['password']?.toString() ?? map['Password']?.toString() ?? '';

    print(
      '🔄 Valores extraídos: id=$id, nombre="$nombreCompleto", rango="$rango", password="${password.length > 10 ? '${password.substring(0, 10)}...' : password}"',
    );

    return UserDto(
      id: id,
      nombreCompleto: nombreCompleto,
      rango: rango,
      password: password,
    );
  }

  Map<String, dynamic> toMap() {
    final mapa = {
      'id': id,
      'nombre_completo': nombreCompleto,
      'rango': rango,
      'password': password,
    };
    print('📤 UserDto.toMap generando: $mapa');
    return mapa;
  }

  String get nombreConRango {
    String prefijo = '';
    switch (rango) {
      case 'SG':
        prefijo = 'S/G';
        break;
      case 'SGI':
        prefijo = 'SGI';
        break;
      case 'OGI':
        prefijo = 'OGI';
        break;
      default:
        prefijo = rango;
    }
    return '$prefijo $nombreCompleto';
  }

  @override
  String toString() {
    return 'UserDto(id: $id, nombre: "$nombreCompleto", rango: "$rango")';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserDto &&
        other.id == id &&
        other.nombreCompleto == nombreCompleto &&
        other.rango == rango;
  }

  @override
  int get hashCode => id.hashCode ^ nombreCompleto.hashCode ^ rango.hashCode;
}
