import 'package:flutter/material.dart';
import 'package:simonbolivar/data/equipos_catalogo.dart';
import 'package:simonbolivar/data/user_dto.dart';
import 'package:simonbolivar/routes/form_router.dart';
import 'package:simonbolivar/view/login_page.dart';

class HomePage extends StatelessWidget {
  final UserDto usuario;
  final Map<String, dynamic> zonaHoraria;
  final String estadoBuque;

  const HomePage({
    super.key,
    required this.usuario,
    required this.zonaHoraria,
    required this.estadoBuque,
  });

  final Color primaryBlue = const Color(0xFF1F4FB2);
  final Color secondaryBlue = const Color(0xFF2F5FD1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [secondaryBlue, primaryBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _header(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _quickActions(),
                      const SizedBox(height: 18),

                      /// 🔥 SECCIONES DINÁMICAS
                      ...equiposCatalogo.entries.map(
                        (entry) => _equipmentSection(
                          title: entry.key,
                          items: entry.value,
                          context: context,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔷 HEADER
  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "ARC Simón Bolívar",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "${usuario.nombreConRango} | ${zonaHoraria['code']} | $estadoBuque",
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
            child: const Text("Cerrar Sesión"),
          ),
        ],
      ),
    );
  }

  // ⚡ ACCIONES RÁPIDAS
  Widget _quickActions() {
    return Column(
      children: [
        _actionCard(
          color: Colors.green,
          icon: Icons.access_time,
          title: "Verificación de Horas",
          subtitle: "Ver estado de todos los equipos",
        ),
        _actionCard(
          color: Colors.purple,
          icon: Icons.show_chart,
          title: "Análisis de Datos",
          subtitle: "Gráficos y tendencias",
        ),
        _actionCard(
          color: Colors.blueGrey,
          icon: Icons.settings,
          title: "Configuración",
          subtitle: "Exportar y sincronizar",
        ),
      ],
    );
  }

  Widget _actionCard({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ⚙️ SECCIÓN DE EQUIPOS
  Widget _equipmentSection({
    required String title,
    required List items,
    required BuildContext context,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          ...items.map(
            (equipo) => ListTile(
              dense: true,
              title: Text(
                equipo.nombre,
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.white70),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormRouter.resolve(
                      equipoId: equipo.id,
                      context: context, // Añadir context
                      equipoNombre: equipo.nombre,
                      usuario: usuario,
                      zonaHoraria: zonaHoraria,
                      estadoBuque: estadoBuque,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
