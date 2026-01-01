// lib/view/register_page.dart

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:simonbolivar/data/user_dao.dart';
import 'package:simonbolivar/data/user_dto.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final Color primaryBlue = const Color(0xFF1F4FB2);
  final Color secondaryBlue = const Color(0xFF2F5FD1);
  final Color greenButton = const Color(0xFF10A93A);

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String selectedRango = 'SG';
  final List<Map<String, dynamic>> rangos = [
    {'codigo': 'SG', 'nombre': 'Suboficial de Guardia (S/G)'},
    {'codigo': 'SGI', 'nombre': 'Suboficial Guardia de Ingenieros (SGI)'},
    {'codigo': 'OGI', 'nombre': 'Oficial Guardia de Ingenieros (OGI)'},
  ];

  final UserDao userDao = UserDao();
  bool registrando = false;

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔐 Icono
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Registro de Usuario",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  "Crear nuevo usuario del sistema",
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),

                const SizedBox(height: 24),

                // 👤 Nombre Completo
                _label("Nombre Completo"),
                const SizedBox(height: 6),
                TextField(
                  controller: nombreController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(hint: "Ej: Juan Pérez"),
                ),

                const SizedBox(height: 16),

                // 🎖️ Rango del usuario
                _label("Rango"),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedRango,
                      isExpanded: true,
                      dropdownColor: primaryBlue,
                      style: const TextStyle(color: Colors.white),
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.white70,
                      ),
                      items: rangos.map((rango) {
                        return DropdownMenuItem<String>(
                          value: rango['codigo'],
                          child: Text(
                            rango['nombre'],
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedRango = newValue!;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 🔑 Contraseña
                _label("Contraseña"),
                const SizedBox(height: 6),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration(hint: "Crear contraseña segura"),
                ),
                const SizedBox(height: 8),
                const Text(
                  "* Mínimo 4 caracteres",
                  style: TextStyle(fontSize: 12, color: Colors.white60),
                ),

                const SizedBox(height: 24),

                // ✅ BOTÓN REGISTRAR
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: registrando ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: registrando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Crear Usuario",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                // ❌ Cancelar
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: registrando
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.25),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Cancelar",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🔐 REGISTRO REAL
  Future<void> _register() async {
    final nombreCompleto = nombreController.text.trim();
    final password = passwordController.text.trim();
    final rango = selectedRango;

    if (nombreCompleto.isEmpty) {
      _showMessage("Complete el nombre completo");
      return;
    }

    if (password.isEmpty) {
      _showMessage("La contraseña es requerida");
      return;
    }

    if (password.length < 4) {
      _showMessage("La contraseña debe tener mínimo 4 caracteres");
      return;
    }

    setState(() => registrando = true);

    try {
      // 🔍 Verificar si ya existe
      final existe = await userDao.existeUsuario(nombreCompleto, rango);
      if (existe) {
        _showMessage("Ya existe un usuario con este nombre y rango");
        return;
      }

      // 🔒 Hash de la contraseña
      final hashedPassword = _hashPassword(password);
      print('🔐 Contraseña hasheada: $hashedPassword');

      // 📦 Crear DTO
      final user = UserDto(
        nombreCompleto: nombreCompleto,
        rango: rango,
        password: hashedPassword,
      );

      // 💾 Guardar en SQLite
      final id = await userDao.insertUser(user);

      print('✅ Usuario creado con ID: $id');
      _showMessage("✅ Usuario creado correctamente");

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pop(context); // volver al login
      }
    } catch (e) {
      print('❌ Error en registro: $e');
      _showMessage("❌ Error al crear usuario");
    } finally {
      if (mounted) {
        setState(() => registrando = false);
      }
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
