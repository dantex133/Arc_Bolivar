import 'package:flutter/material.dart';
import 'package:simonbolivar/data/user_dto.dart';
import '../utils/timezones.dart';
import 'ship_status_page.dart';

class TimezonePage extends StatefulWidget {
  final UserDto usuario;

  const TimezonePage({super.key, required this.usuario});

  @override
  State<TimezonePage> createState() => _TimezonePageState();
}

class _TimezonePageState extends State<TimezonePage> {
  String? selectedZone;

  final Color primaryBlue = const Color(0xFF1F4FB2);
  final Color secondaryBlue = const Color(0xFF2F5FD1);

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
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ⏱ ICONO
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                  ),
                  child: const Icon(
                    Icons.access_time,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Zona Horaria del Buque",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Seleccione la zona horaria actual",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 20),

                // 🌍 LISTA DE ZONAS
                ...TIMEZONES.map((zone) => _timezoneItem(zone)).toList(),

                const SizedBox(height: 16),

                // ⚠️ NOTA
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Nota: La zona horaria afecta el registro de fecha y hora de todas las rondas.",
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 20),

                // ✅ CONFIRMAR
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: selectedZone == null ? null : _confirmZone,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text("Confirmar Zona Horaria"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🔘 ITEM DE ZONA HORARIA
  Widget _timezoneItem(Map<String, dynamic> zone) {
    final isSelected = selectedZone == zone['code'];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? Colors.green.withOpacity(0.3)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isSelected ? Colors.green : Colors.white24),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.public,
          color: Colors.white,
        ),
        title: Text(zone['code'], style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          zone['name'],
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        onTap: () {
          setState(() {
            selectedZone = zone['code'];
          });
        },
      ),
    );
  }

  // 💾 CONFIRMAR ZONA HORARIA
  void _confirmZone() {
    final zone = TIMEZONES.firstWhere((z) => z['code'] == selectedZone);

    print('👤 Usuario: ${widget.usuario.nombreConRango}');
    print('🌍 Zona seleccionada: ${zone['code']}');
    print('⏱ Offset UTC: ${zone['offset']}');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ShipStatusPage(usuario: widget.usuario, zonaHoraria: zone),
      ),
    );
  }
}
