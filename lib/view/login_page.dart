// lib/view/login_page.dart

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:simonbolivar/data/user_dao.dart';
import 'package:simonbolivar/data/user_dto.dart';
import 'package:simonbolivar/view/register_page.dart';
import 'package:simonbolivar/view/timezone_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Color primaryBlue = const Color(0xFF1F4FB2);
  final Color secondaryBlue = const Color(0xFF2F5FD1);
  final Color greenButton = const Color(0xFF10A93A);

  final TextEditingController passwordController = TextEditingController();
  final UserDao userDao = UserDao();

  String? selectedUserId;
  List<UserDto> usuarios = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    print('🚀 LoginPage initState');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _inicializarApp();
    });
  }

  Future<void> _inicializarApp() async {
    print('🔄 Inicializando aplicación...');
    setState(() => cargando = true);

    // Ejecutar debug completo
    await userDao.debugCompleto();

    // Crear usuarios de ejemplo si no hay ninguno
    await userDao.crearUsuariosDeEjemplo();

    // Cargar usuarios
    await _cargarUsuarios();

    setState(() => cargando = false);
  }

  Future<void> _cargarUsuarios() async {
    print('🔄 _cargarUsuarios() llamado');

    try {
      final listaUsuarios = await userDao.getAllUsers();
      print('✅ getAllUsers() devolvió: ${listaUsuarios.length} usuarios');

      setState(() {
        usuarios = listaUsuarios;
        if (usuarios.isNotEmpty) {
          selectedUserId = usuarios.first.id?.toString();
          print('✅ Usuario seleccionado: ${usuarios.first.nombreConRango}');
        } else {
          print('⚠️ No hay usuarios en la lista');
        }
      });
    } catch (e) {
      print('❌ Error en _cargarUsuarios: $e');
      setState(() {
        usuarios = [];
      });
    }
  }

  UserDto? get selectedUser {
    if (selectedUserId == null || usuarios.isEmpty) return null;

    try {
      final usuario = usuarios.firstWhere(
        (user) => user.id?.toString() == selectedUserId,
      );
      return usuario;
    } catch (e) {
      print('⚠️ Usuario seleccionado no encontrado, usando primero');
      return usuarios.isNotEmpty ? usuarios.first : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [secondaryBlue, primaryBlue],
          ),
        ),
        child: Center(
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white24),
            ),
            child: cargando
                ? _buildCargando()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🔐 Icono
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Icon(Icons.lock, color: primaryBlue, size: 30),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        "Inicio de Sesión",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        "Sistema de Guardia ARC Simón Bolívar",
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),

                      const SizedBox(height: 32),

                      // 👤 Selección de Usuario
                      _label("Usuario (${usuarios.length} disponibles)"),
                      const SizedBox(height: 6),

                      if (usuarios.isEmpty)
                        _buildSinUsuarios()
                      else
                        _buildDropdownUsuario(),

                      const SizedBox(height: 16),

                      // 🔑 Contraseña
                      _label("Contraseña"),
                      const SizedBox(height: 6),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration(
                          hint: "Ingrese su contraseña",
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ✅ BOTÓN INICIAR SESIÓN
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: greenButton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Iniciar Sesión",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 🔧 Botones de debug
                      _buildBotonesDebug(),

                      const SizedBox(height: 12),

                      // 🔗 Ir al registro
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text(
                          "¿No tienes cuenta? Regístrate",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCargando() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(color: Colors.white),
        const SizedBox(height: 16),
        const Text(
          "Cargando usuarios...",
          style: TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _inicializarApp,
          child: const Text(
            "Reintentar",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  Widget _buildSinUsuarios() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "No hay usuarios registrados",
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () {
                    userDao.crearUsuariosDeEjemplo().then(
                      (_) => _cargarUsuarios(),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    "Crear usuarios de ejemplo",
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownUsuario() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedUserId,
          isExpanded: true,
          dropdownColor: primaryBlue,
          style: const TextStyle(color: Colors.white),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
          hint: Text(
            "Seleccione un usuario (${usuarios.length})",
            style: const TextStyle(color: Colors.white70),
          ),
          items: usuarios.map((usuario) {
            return DropdownMenuItem<String>(
              value: usuario.id?.toString(),
              child: Text(
                usuario.nombreConRango,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              selectedUserId = newValue;
              passwordController.clear();
            });
          },
        ),
      ),
    );
  }

  Widget _buildBotonesDebug() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () async {
              print('🔧 Botón debug presionado');
              setState(() => cargando = true);
              await userDao.debugCompleto();
              await _cargarUsuarios();
              setState(() => cargando = false);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withOpacity(0.3)),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text(
              "Debug BD",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: () async {
              print('🔄 Recargando usuarios...');
              setState(() => cargando = true);
              await _cargarUsuarios();
              setState(() => cargando = false);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.blue.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text(
              "Recargar",
              style: TextStyle(color: Colors.blue, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  // 🔐 LOGIN REAL
  Future<void> _login() async {
    if (selectedUser == null) {
      _showMessage("Seleccione un usuario");
      return;
    }

    final password = passwordController.text.trim();

    if (password.isEmpty) {
      _showMessage("Ingrese la contraseña");
      return;
    }

    // 🔒 Hash de la contraseña ingresada
    final hashedPassword = _hashPassword(password);
    print('🔐 Contraseña ingresada: $password');
    print('🔐 Hash generado: $hashedPassword');

    // 🔍 Verificar credenciales
    final usuarioValido = await userDao.login(
      selectedUser!.nombreCompleto,
      selectedUser!.rango,
      hashedPassword,
    );

    if (usuarioValido != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TimezonePage(usuario: usuarioValido)),
      );
      print('✅ Login exitoso para ${usuarioValido.nombreConRango}');
      // Navegar a la pantalla principal
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage(user: usuarioValido)));
    } else {
      _showMessage("Contraseña incorrecta");
      print('❌ Contraseña incorrecta para ${selectedUser!.nombreConRango}');
      print('❌ Hash esperado: ${selectedUser!.password}');
      print('❌ Hash recibido: $hashedPassword');
    }
  }

  // 🔒 HASH
  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  // 🔔 Mensajes
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  // 🎨 Helpers UI
  static Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
  }

  static InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.2),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
