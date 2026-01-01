// En lib/routes/form_router.dart - VERSIÓN CORREGIDA
import 'package:flutter/material.dart';
import 'package:simonbolivar/view/forms/bomba_hidraulica_form_page.dart';
import 'package:simonbolivar/view/forms/compresor_aire_form_page.dart';
import 'package:simonbolivar/view/forms/compresor_frigorifico_form_page.dart';
import 'package:simonbolivar/view/forms/desalinizador_form_page.dart';
import 'package:simonbolivar/view/forms/engranaje_reductor_form_page.dart';
import 'package:simonbolivar/view/forms/manejadora_aire_form_page.dart';
import 'package:simonbolivar/view/forms/motor_propulsor_form_page.dart';
import 'package:simonbolivar/view/forms/motor_generador_form_page.dart';
import 'package:simonbolivar/view/forms/planta_aa_form_page.dart';
import 'package:simonbolivar/view/forms/purificador_deoiler_form_page.dart';
import '../data/user_dto.dart';

class FormRouter {
  static Widget resolve({
    required BuildContext context, // Añadir context
    required String equipoId,
    required String equipoNombre,
    required UserDto usuario,
    required Map<String, dynamic> zonaHoraria,
    required String estadoBuque,
  }) {
    print("🚀 FormRouter: $equipoId - $equipoNombre");

    // Casos específicos
    switch (equipoId) {
      // Motores propulsores
      case "motor-propulsor-1":
      case "motor-propulsor-2":
        return MotorPropulsorFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
        );

      // ✅ MOTORES GENERADORES CON IDs CORRECTOS
      case "motor-generador-1":
      case "motor-generador-2":
      case "motor-generador-3":
        print("✅ Generador detectado: $equipoId");
        return MotorGeneradorFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroGenerador: int.parse(equipoId.split('-').last),
        );

      // ✅ COMPRESORES FRIGORÍFICOS
      case "compresor-frigorifico-1":
      case "compresor-frigorifico-2":
        return CompresorFrigorificoFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroCompresor: int.parse(equipoId.split('-').last),
        );

      // ✅ PURIFICADOR / DEOILER
      case "purificador-combustible-1":
        return PurificadorDeoilerFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          esDeoiler: false, // Es Purificador
        );

      case "Deoiler":
        return PurificadorDeoilerFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          esDeoiler: true, // Es Deoiler
        );

      // ✅ COMPRESORES DE AIRE COMPRIMIDO
      case "Compresor-aire-1":
      case "Compresor-aire-2":
        return CompresorAireFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroCompresor: int.parse(equipoId.split('-').last),
        );
      // ✅ BOMBAS HIDRÁULICAS BOW THRUSTER
      case "Bomba-hidraulica-bow-thruster-1":
      case "Bomba-hidraulica-bow-thruster-2":
        return BombaHidraulicaFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroBomba: int.parse(equipoId.split('-').last),
        );
      // ✅ ENGRANAJES REDUCTORES
      case "Engranaje-reductor-1":
      case "Engranaje-reductor-2":
        return EngranajeReductorFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroEngranaje: int.parse(equipoId.split('-').last),
        );

      // ✅ DESALINIZADORES
      case "desalinizador-proa":
        return DesalinizadorFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          ubicacion: 'proa',
        );

      case "desalinizador-popa":
        return DesalinizadorFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          ubicacion: 'popa',
        );

      // ✅ PLANTAS A/A
      case "Aa-planta-1":
      case "Aa-planta-2":
        return PlantaAAFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroPlanta: int.parse(equipoId.split('-').last),
        );

      // ✅ MANEJADORAS DE AIRE (normales)
      case "Manejadora-aire-1":
      case "Manejadora-aire-2":
      case "Manejadora-aire-3":
      case "Manejadora-aire-4":
        return ManejadoraAireFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          numeroManejadora: int.parse(equipoId.split('-').last),
          esCassette: false,
        );

      // ✅ MANEJADORA CASSETTE
      case "Manejadora-aire-cassette":
        return ManejadoraAireFormPage(
          idEquipo: equipoId,
          nombreEquipo: equipoNombre,
          usuario: usuario,
          zonaHoraria: zonaHoraria,
          estadoBuque: estadoBuque,
          esCassette: true,
        );

      default:
        // Si no está implementado, mostrar placeholder
        return _buildFormPlaceholder(
          context: context,
          equipoNombre: equipoNombre,
        );
    }
  }

  static Widget _buildFormPlaceholder({
    required BuildContext context,
    required String equipoNombre,
  }) {
    return Scaffold(
      appBar: AppBar(
        title: Text(equipoNombre),
        backgroundColor: const Color(0xFF1F4FB2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.engineering, size: 60, color: Color(0xFF1F4FB2)),
            const SizedBox(height: 20),
            const Text(
              "Formulario en Desarrollo",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F4FB2),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              equipoNombre,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F4FB2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
              ),
              child: const Text('Volver al Listado'),
            ),
          ],
        ),
      ),
    );
  }
}
