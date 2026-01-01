import 'package:flutter/material.dart';
import 'package:simonbolivar/data/user_dto.dart';
import 'package:simonbolivar/view/home_page.dart';

class ShipStatusPage extends StatefulWidget {
  final UserDto usuario;
  final Map<String, dynamic> zonaHoraria;

  const ShipStatusPage({
    super.key,
    required this.usuario,
    required this.zonaHoraria,
  });

  @override
  State<ShipStatusPage> createState() => _ShipStatusPageState();
}

class _ShipStatusPageState extends State<ShipStatusPage> {
  final Color primaryBlue = const Color(0xFF1F4FB2);
  final Color secondaryBlue = const Color(0xFF2F5FD1);

  String? selectedStatus;

  final List<Map<String, dynamic>> estados = [
    {'code': 'NAV', 'label': 'Navegando', 'icon': Icons.directions_boat},
    {'code': 'PUERTO', 'label': 'En Puerto', 'icon': Icons.anchor},
    {'code': 'FONDEADO', 'label': 'Fondeado', 'icon': Icons.waves},
    {'code': 'MANT', 'label': 'En Mantenimiento', 'icon': Icons.build},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [secondaryBlue, primaryBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🚢 ICONO
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                  child: const Icon(
                    Icons.security,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Condición de la Unidad",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Zona horaria: ${widget.zonaHoraria['name']}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),

                const SizedBox(height: 18),

                // 📋 ESTADOS
                ...estados.map(_estadoItem).toList(),

                const SizedBox(height: 20),

                // ✅ CONFIRMAR
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: selectedStatus == null ? null : _confirmarEstado,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Confirmar Estado del Buque",
                      style: TextStyle(fontSize: 15),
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

  // 🔘 ITEM ESTADO
  Widget _estadoItem(Map<String, dynamic> estado) {
    final isSelected = selectedStatus == estado['code'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected
            ? Colors.green.withOpacity(0.3)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? Colors.green : Colors.white24),
      ),
      child: ListTile(
        leading: Icon(estado['icon'], color: Colors.white),
        title: Text(
          estado['label'],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Colors.white)
            : null,
        onTap: () {
          setState(() {
            selectedStatus = estado['code'];
          });
        },
      ),
    );
  }

  // 💾 CONFIRMAR ESTADO
  void _confirmarEstado() {
    final estado = estados.firstWhere((e) => e['code'] == selectedStatus);

    print('👤 Usuario: ${widget.usuario.nombreConRango}');
    print('🌍 Zona horaria: ${widget.zonaHoraria['code']}');
    print('🚢 Estado del buque: ${estado['label']}');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Estado seleccionado: ${estado['label']}")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          usuario: widget.usuario,
          zonaHoraria: widget.zonaHoraria,
          estadoBuque: estado['label'],
        ),
      ),
    );
  }
}
