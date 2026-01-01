// motor_propulsor_form_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// ignore: unused_import
import 'package:intl/intl.dart';
import 'package:simonbolivar/data/database_helper.dart';
import '../../data/user_dto.dart';

class MotorPropulsorFormPage extends StatefulWidget {
  final String idEquipo;
  final String nombreEquipo;
  final UserDto usuario;
  final Map<String, dynamic> zonaHoraria;
  final String estadoBuque;

  const MotorPropulsorFormPage({
    super.key,
    required this.idEquipo,
    required this.nombreEquipo,
    required this.usuario,
    required this.zonaHoraria,
    required this.estadoBuque,
  });

  @override
  State<MotorPropulsorFormPage> createState() => _MotorPropulsorFormPageState();
}

class _MotorPropulsorFormPageState extends State<MotorPropulsorFormPage> {
  final _formKey = GlobalKey<FormState>();

  // 🎨 COLORES DEL PROTOTIPO
  static const Color primaryBlue = Color(0xFF1F4FB2);
  static Color get secondaryBlue => Color(0xFF4F6CC6);
  // ignore: unused_field
  static const Color accentBlue = Color(0xFF1A3E9B);
  static const Color backgroundBlue = Color(0xFF0F2D7A);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFFE6E8F0);
  static const Color textGray = Color(0xFFA0A8C9);
  static const Color successGreen = Color(0xFF4CAF50);

  String? horaSeleccionada;
  String? condicionUnidad;
  List<UserDto> sgiUsuarios = [];
  List<UserDto> ogiUsuarios = [];

  String sgiSeleccionado = 'No aplica';
  String ogiSeleccionado = 'No aplica';

  late DateTime now;
  late int horaActual;

  final Map<String, TextEditingController> ctrls = {
    'Horas Motor (hrs)': TextEditingController(),
    'Consumo (L/h)': TextEditingController(),
    'RPM': TextEditingController(),
    'HT - Presión Agua Camisas (kPa)': TextEditingController(),
    'LT - Temperatura Refrigerante (°C)': TextEditingController(),
    'Presión de Combustible (kPa)': TextEditingController(),
    'Presión Diferencial Combustible (kPa)': TextEditingController(),
    'Presión de Aceite (kPa)': TextEditingController(),
    'Temperatura de Aceite (°C)': TextEditingController(),
    'Presión Carter (kPa)': TextEditingController(),
    'T. Aceite Cojinete de empuje (°C)': TextEditingController(),
    'Voltaje Batería (V)': TextEditingController(),

    // Lado Motor
    'Lado Izquierdo (°C)': TextEditingController(),
    'Lado Derecho (°C)': TextEditingController(),

    // Agua de Mar
    'T. Entrada Agua de Mar (°C)': TextEditingController(),
    'T. Salida Agua de Mar (°C)': TextEditingController(),
    'P. Entrada Agua de Mar (psi)': TextEditingController(),
    'P. Salida Agua de Mar (psi)': TextEditingController(),
  };

  final obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    horaActual = now.hour;
    _cargarSupervisores();
  }

  Future<void> _cargarSupervisores() async {
    final db = DatabaseHelper.instance;

    final sgi = await db.getUsuariosPorRango('SGI');
    final ogi = await db.getUsuariosPorRango('OGI');

    setState(() {
      sgiUsuarios = sgi;
      ogiUsuarios = ogi;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: _buildAppBar(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información básica compacta
              _buildInfoCompact(),
              const SizedBox(height: 20),

              // Sección Hora de Ronda
              _buildSectionTitle('Hora de Ronda *'),
              _buildSectionSubtitle(
                'Solo se pueden seleccionar horas pasadas. Las horas futuras están deshabilitadas.',
              ),
              _buildTimeGrid(),
              const SizedBox(height: 24),

              // Sección Supervisión
              _buildSectionTitle('Supervisión'),
              _buildSectionSubtitle('(Requerido para navegación)'),

              _buildSupervisionField(
                label: 'SGI - Suboficial Guardia Ingenieros',
                value: sgiSeleccionado,
                usuarios: sgiUsuarios,
                onChanged: (v) => setState(() => sgiSeleccionado = v!),
              ),
              const SizedBox(height: 16),

              _buildSupervisionField(
                label: 'OGI - Oficial Guardia Ingenieros',
                value: ogiSeleccionado,
                usuarios: ogiUsuarios,
                onChanged: (v) => setState(() => ogiSeleccionado = v!),
              ),
              const SizedBox(height: 12),

              _buildInfoAlert(
                'Durante navegación, debe registrarse al menos un SGI u OGI cada 4 horas',
              ),
              const SizedBox(height: 24),

              // Sección Condición Unidad
              _buildSectionTitle('Condición Unidad *'),
              _buildConditionDropdown(),
              const SizedBox(height: 24),

              // Sección Parámetros Técnicos
              _buildSectionTitle('Parámetros Técnicos'),
              _buildTechnicalFields(),
              const SizedBox(height: 24),

              // Sección Observaciones
              _buildSectionTitle('Observaciones Generales'),
              TextFormField(
                controller: obsCtrl,
                maxLines: 3,
                style: TextStyle(color: textWhite, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Ingrese cualquier observación relevante...',
                  hintStyle: TextStyle(color: textGray),
                  filled: true,
                  fillColor: secondaryBlue.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomButtons(),
    );
  }

  // ================= APP BAR SIMPLIFICADO =================

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: primaryBlue,
    elevation: 2,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.nombreEquipo,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          'Formulario de Lectura',
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
        ),
      ],
    ),
    actions: [
      Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'ID: ${widget.idEquipo}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );

  // ================= INFORMACIÓN COMPACTA =================

  Widget _buildInfoCompact() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: secondaryBlue.withOpacity(0.2),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: secondaryBlue.withOpacity(0.3), width: 1),
    ),
    child: Row(
      children: [
        // Columna 1: Supervisor
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Supervisor',
                style: TextStyle(color: textGray, fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                widget.usuario.nombreConRango,
                style: TextStyle(
                  color: textWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // Separador
        Container(
          height: 30,
          width: 1,
          color: secondaryBlue.withOpacity(0.3),
          margin: const EdgeInsets.symmetric(horizontal: 12),
        ),

        // Columna 2: Zona Horaria
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zona Horaria',
                style: TextStyle(color: textGray, fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                widget.zonaHoraria['code'] ?? 'N/A',
                style: TextStyle(
                  color: textWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Separador
        Container(
          height: 30,
          width: 1,
          color: secondaryBlue.withOpacity(0.3),
          margin: const EdgeInsets.symmetric(horizontal: 12),
        ),

        // Columna 3: Condición
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Condición',
                style: TextStyle(color: textGray, fontSize: 11),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: _getEstadoDotColor(widget.estadoBuque),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.estadoBuque,
                      style: TextStyle(
                        color: textWhite,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Color _getEstadoDotColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'navegando':
        return Colors.green;
      case 'en puerto':
        return Colors.blue;
      case 'fondeado':
        return Colors.orange;
      case 'mantenimiento':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ================= COMPONENTES DE FORMULARIO =================

  Widget _buildSectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        color: textWhite,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _buildSectionSubtitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: TextStyle(color: textGray, fontSize: 12)),
  );

  Widget _buildTimeGrid() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: List.generate(24, (i) {
      final hora = (9 + i) % 24;
      final label = hora.toString().padLeft(2, '0');
      final disabled = hora > horaActual;
      final isSelected = horaSeleccionada == '$label:00';

      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: successGreen.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: ChoiceChip(
          label: Text(
            '$label:00',
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : const Color.fromARGB(255, 0, 0, 0),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          selected: isSelected,
          onSelected: disabled
              ? null
              : (_) => setState(() => horaSeleccionada = '$label:00'),
          disabledColor: Colors.black26,
          selectedColor: successGreen,
          backgroundColor: secondaryBlue.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: isSelected ? successGreen : secondaryBlue.withOpacity(0.5),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      );
    }),
  );

  Widget _buildSupervisionField({
    required String label,
    required String value,
    required List<UserDto> usuarios,
    required Function(String?) onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: textLight,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          filled: true,
          fillColor: secondaryBlue.withOpacity(0.4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        dropdownColor: primaryBlue,
        style: TextStyle(color: textWhite, fontSize: 13),
        icon: Icon(Icons.arrow_drop_down, color: textWhite),
        items: [
          DropdownMenuItem<String>(
            value: 'No aplica',
            child: Text('No aplica', style: TextStyle(color: textGray)),
          ),
          ...usuarios.map(
            (u) => DropdownMenuItem<String>(
              value: u.nombreConRango,
              child: Text(u.nombreConRango, style: TextStyle(color: textWhite)),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    ],
  );

  Widget _buildInfoAlert(String text) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.amber.withOpacity(0.1),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
    ),
    child: Row(
      children: [
        Icon(Icons.info_outline, color: Colors.amber, size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.amber, fontSize: 11, height: 1.3),
          ),
        ),
      ],
    ),
  );

  Widget _buildConditionDropdown() => DropdownButtonFormField<String>(
    decoration: InputDecoration(
      hintText: 'Seleccionar condición...',
      hintStyle: TextStyle(color: textGray),
      filled: true,
      fillColor: secondaryBlue.withOpacity(0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    dropdownColor: primaryBlue,
    style: TextStyle(color: textWhite, fontSize: 13),
    icon: Icon(Icons.arrow_drop_down, color: textWhite),
    items: const [
      DropdownMenuItem(value: 'Navegando', child: Text('Navegando')),
      DropdownMenuItem(value: 'En Puerto', child: Text('En Puerto')),
      DropdownMenuItem(value: 'Fondeado', child: Text('Fondeado')),
      DropdownMenuItem(value: 'Mantenimiento', child: Text('Mantenimiento')),
    ],
    onChanged: (v) => setState(() => condicionUnidad = v),
  );

  Widget _buildTechnicalFields() => Column(
    children: _ctrls.entries.map((entry) {
      final titulo = entry.key;
      final controller = entry.value;

      final rango = _getRangoParaCampo(titulo);

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: TextStyle(
                color: textLight,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: TextStyle(color: textWhite, fontSize: 13),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
              ],
              decoration: InputDecoration(
                hintText: rango.split(' - ')[0],
                hintStyle: TextStyle(color: textGray),
                filled: true,
                fillColor: secondaryBlue.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    rango.split(' ').last,
                    style: TextStyle(color: textGray, fontSize: 12),
                  ),
                ),
                suffixIconConstraints: const BoxConstraints(minWidth: 40),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                'Rango: $rango',
                style: TextStyle(color: textGray, fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );

  String _getRangoParaCampo(String titulo) {
    final rangos = {
      'Horas Motor (hrs)': '0 - 999999 hrs',
      'Consumo (L/h)': '0 - 1000 L/h',
      'RPM': '0 - 2500 rpm',
      'HT - Presión Agua Camisas (kPa)': '0 - 300 kPa',
      'LT - Temperatura Refrigerante (°C)': '0 - 120 °C',
      'Presión de Combustible (kPa)': '0 - 1000 kPa',
      'Presión Diferencial Combustible (kPa)': '0 - 200 kPa',
      'Presión de Aceite (kPa)': '0 - 900 kPa',
      'Temperatura de Aceite (°C)': '0 - 120 °C',
      'Presión Carter (kPa)': '-2 - 2 kPa',
      'T. Aceite Cojinete de empuje (°C)': '0 - 120 °C',
      'Voltaje Batería (V)': '0 - 30 V',
      'Lado Izquierdo (°C)': '0 - 800 °C',
      'Lado Derecho (°C)': '0 - 800 °C',
      'T. Entrada Agua de Mar (°C)': '-10 - 100 °C',
      'T. Salida Agua de Mar (°C)': '0 - 100 °C',
      'P. Entrada Agua de Mar (psi)': '-10 - 20 psi',
      'P. Salida Agua de Mar (psi)': '0 - 20 psi',
    };

    return rangos[titulo] ?? 'Valor numérico';
  }

  Widget _buildBottomButtons() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: primaryBlue,
      border: Border(
        top: BorderSide(color: secondaryBlue.withOpacity(0.5), width: 1),
      ),
    ),
    child: SafeArea(
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: textWhite,
                side: const BorderSide(color: Colors.white70),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                print('FORMULARIO COMPLETO OK');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: successGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
              child: const Text('Guardar Lectura'),
            ),
          ),
        ],
      ),
    ),
  );

  Map<String, TextEditingController> get _ctrls => ctrls;
}
