class User {
  final int? id;
  final String nombre;
  final String username;
  final String passwordHash;
  final String rol; // S/G, SGI, OGI

  User({
    this.id,
    required this.nombre,
    required this.username,
    required this.passwordHash,
    required this.rol,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'username': username,
      'password': passwordHash,
      'rol': rol,
    };
  }
}
