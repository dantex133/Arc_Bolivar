// compresor_frigorifico_form_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simonbolivar/data/database_helper.dart';
import '../../data/user_dto.dart';

class CompresorFrigorificoFormPage extends StatefulWidget {
  final String idEquipo;
  final String nombreEquipo;
  final UserDto usuario;
  final Map<String, dynamic> zonaHoraria;
  final String estadoBuque;
  final int? numeroCompresor;

  const CompresorFrigorificoFormPage({
    super.key,
    required this.idEquipo,
    required this.nombreEquipo,
    required this.usuario,
    required this.zonaHoraria,
    required this.estadoBuque,
    this.numeroCompresor,
  });

  @override
  State<CompresorFrigorificoFormPage> createState() =>
      _CompresorFrigorificoFormPageState();
}

class _CompresorFrigorificoFormPageState
    extends State<CompresorFrigorificoFormPage> {
  final _formKey = GlobalKey<FormState>();

  // 🎨 COLORES DEL PROTOTIPO
  static const Color primaryBlue = Color(0xFF1F4FB2);
  static Color get secondaryBlue => Color(0xFF4F6CC6);
  static const Color backgroundBlue = Color(0xFF0F2D7A);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFFE6E8F0);
  static const Color textGray = Color(0xFFA0A8C9);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed = Color(0xFFF44336);

  String? horaSeleccionada;
  String? condicionUnidad;
  List<UserDto> sgiUsuarios = [];
  List<UserDto> ogiUsuarios = [];

  String sgiSeleccionado = 'No aplica';
  String ogiSeleccionado = 'No aplica';

  late DateTime now;
  late int horaActual;

  // ✅ CONTROLADORES ALINEADOS CON LA GUÍA
  final Map<String, TextEditingController> ctrls = {
    // Parámetros Compresor (Sección 1)
    'P. Succión (bar)': TextEditingController(),
    'P. Descarga (bar)': TextEditingController(),
    'Amperaje (A)': TextEditingController(),

    // Parámetros Sistema (Sección 2)
    'Frecuencia (Hz)': TextEditingController(),
    'RPM Motor (rpm)': TextEditingController(),
    'Presión Succión Bomba (bar)': TextEditingController(),
    'Presión Descarga Bomba (bar)': TextEditingController(),
    'Temperatura Motor (°C)': TextEditingController(),

    // Condensador (Sección 3)
    'P. Entrada Condensador (bar)': TextEditingController(),
    'P. Salida Condensador (bar)': TextEditingController(),

    // Temperaturas Sistema (Sección 4)
    'Temperatura Succión (°C)': TextEditingController(),
    'Temperatura Descarga (°C)': TextEditingController(),

    // Temperaturas Cuartos Fríos (Sección 5)
    'Temperatura Planta Vegetales (°C)': TextEditingController(),
    'Temperatura Planta Carnes (°C)': TextEditingController(),
    'Temperatura Local Vegetales (°C)': TextEditingController(),
    'Temperatura Local Carnes (°C)': TextEditingController(),
  };

  // ✅ DROPDOWNS ALINEADOS CON LA GUÍA
  String nivelAceiteCompresor = '--';
  String nivelRefrigeranteAcumulador = '--';
  String estadoMirillaLiquido = '--';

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
                'En puerto/fondeado/mantenimiento, registre al menos una vez por guardia',
              ),
              const SizedBox(height: 24),

              // Sección Condición Unidad
              _buildSectionTitle('Condición Unidad *'),
              _buildConditionDropdown(),
              const SizedBox(height: 24),

              // ================= SECCIÓN 1: PARÁMETROS COMPRESOR =================
              _buildSectionTitle('Parámetros Compresor'),
              ..._buildFieldsGroup([
                'P. Succión (bar)',
                'P. Descarga (bar)',
                'Amperaje (A)',
              ]),
              const SizedBox(height: 12),

              // Niveles (Dropdowns)
              _buildLevelDropdown(
                label: 'Nivel Aceite Compresor',
                value: nivelAceiteCompresor,
                items: const ['--', 'Normal(1/4 - 3/4)', 'Bajo', 'Alto'],
                onChanged: (v) => setState(() => nivelAceiteCompresor = v!),
              ),
              const SizedBox(height: 12),

              _buildLevelDropdown(
                label: 'Nivel Refrigerante Acumulador',
                value: nivelRefrigeranteAcumulador,
                items: const ['--', 'Normal(1/4 - 3/4)', 'Bajo', 'Alto'],
                onChanged: (v) =>
                    setState(() => nivelRefrigeranteAcumulador = v!),
              ),
              const SizedBox(height: 12),

              _buildLevelDropdown(
                label: 'Mirilla Líquido',
                value: estadoMirillaLiquido,
                items: const ['--', 'Líquido', 'Vapor-Líquido', 'Vapor'],
                onChanged: (v) => setState(() => estadoMirillaLiquido = v!),
              ),
              const SizedBox(height: 24),

              // ================= SECCIÓN 2: PARÁMETROS SISTEMA =================
              _buildSectionTitle('Parámetros del Sistema'),
              ..._buildFieldsGroup([
                'Frecuencia (Hz)',
                'RPM Motor (rpm)',
                'Presión Succión Bomba (bar)',
                'Presión Descarga Bomba (bar)',
                'Temperatura Motor (°C)',
              ]),
              const SizedBox(height: 24),

              // ================= SECCIÓN 3: CONDENSADOR =================
              _buildSectionTitle('Condensador'),
              ..._buildFieldsGroup([
                'P. Entrada Condensador (bar)',
                'P. Salida Condensador (bar)',
              ]),
              const SizedBox(height: 24),

              // ================= SECCIÓN 4: TEMPERATURAS SISTEMA =================
              _buildSectionTitle('Temperaturas del Sistema'),
              ..._buildFieldsGroup([
                'Temperatura Succión (°C)',
                'Temperatura Descarga (°C)',
              ]),
              const SizedBox(height: 24),

              // ================= SECCIÓN 5: TEMPERATURAS CUARTOS FRÍOS =================
              _buildSectionTitle('Temperaturas Cuartos Fríos'),
              ..._buildFieldsGroup([
                'Temperatura Planta Vegetales (°C)',
                'Temperatura Planta Carnes (°C)',
                'Temperatura Local Vegetales (°C)',
                'Temperatura Local Carnes (°C)',
              ]),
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

              const SizedBox(
                height: 80,
              ), // Espacio extra para botones flotantes
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomButtons(),
    );
  }

  // ================= APP BAR =================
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
              color: isSelected ? Colors.white : Colors.black,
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
      hintText: 'Seleccionar...',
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
      DropdownMenuItem(value: 'En Servicio', child: Text('En Servicio')),
      DropdownMenuItem(value: 'Stand By', child: Text('Stand By')),
      DropdownMenuItem(value: 'Parado', child: Text('Parado')),
      DropdownMenuItem(value: 'Mantenimiento', child: Text('Mantenimiento')),
      DropdownMenuItem(value: 'Falla', child: Text('Falla')),
      DropdownMenuItem(value: 'Defrost', child: Text('Defrost')),
    ],
    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'Seleccione una condición';
      }
      return null;
    },
    onChanged: (v) => setState(() => condicionUnidad = v),
  );

  List<Widget> _buildFieldsGroup(List<String> campos) {
    return campos.map((titulo) {
      return _buildFieldWithRange(titulo, ctrls[titulo]!);
    }).toList();
  }

  Widget _buildFieldWithRange(String titulo, TextEditingController controller) {
    final esRequerido = _esCampoRequerido(titulo);
    final rango = _getRangoParaCampo(titulo);
    final hint = _getHintParaCampo(titulo);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                titulo,
                style: TextStyle(
                  color: textLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (esRequerido) ...[
                const SizedBox(width: 4),
                Text(
                  '*',
                  style: TextStyle(
                    color: errorRed,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textWhite, fontSize: 13),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
            ],
            validator: esRequerido
                ? (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo requerido';
                    }
                    final numValue = num.tryParse(value);
                    if (numValue == null) {
                      return 'Valor numérico requerido';
                    }
                    // Validar rango si es posible
                    final limites = _getLimitesRango(titulo);
                    if (limites != null) {
                      final (min, max) = limites;
                      if (numValue < min || numValue > max) {
                        return 'Fuera de rango ($rango)';
                      }
                    }
                    return null;
                  }
                : null,
            decoration: InputDecoration(
              hintText: hint,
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
                  titulo.split(' ').last,
                  style: TextStyle(color: textGray, fontSize: 12),
                ),
              ),
              suffixIconConstraints: const BoxConstraints(minWidth: 40),
              errorStyle: TextStyle(color: errorRed, fontSize: 10),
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
  }

  Widget _buildLevelDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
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
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              hintText: 'Seleccionar...',
              hintStyle: TextStyle(color: textGray),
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
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item, style: TextStyle(color: textWhite)),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  String _getRangoParaCampo(String titulo) {
    final rangos = {
      // Parámetros Compresor
      'P. Succión (bar)': '-5 - 10 bar',
      'P. Descarga (bar)': '8 - 23 bar',
      'Amperaje (A)': 'Depende del compresor',

      // Parámetros del sistema
      'Frecuencia (Hz)': '0 - 61 Hz',
      'RPM Motor (rpm)': '0 - 1850 rpm',
      'Presión Succión Bomba (bar)': '-0.6 - 2 bar',
      'Presión Descarga Bomba (bar)': '0.5 - 2 bar',
      'Temperatura Motor (°C)': '0 - 120 °C',

      // Condensador
      'P. Entrada Condensador (bar)': 'mín. 0 bar',
      'P. Salida Condensador (bar)': 'mín. 0 bar',

      // Temperaturas del sistema
      'Temperatura Succión (°C)': 'mín. -50 °C',
      'Temperatura Descarga (°C)': '-5 - 150 °C',

      // Temperaturas de cuartos fríos
      'Temperatura Planta Vegetales (°C)': '0.1 - 40 °C',
      'Temperatura Planta Carnes (°C)': 'mín. -20 °C',
      'Temperatura Local Vegetales (°C)': '0 - 50 °C',
      'Temperatura Local Carnes (°C)': 'mín. -50 °C',
    };

    return rangos[titulo] ?? 'Ingrese valor';
  }

  String _getHintParaCampo(String titulo) {
    final hints = {
      'P. Succión (bar)': '-5 - 10',
      'P. Descarga (bar)': '8 - 23',
      'Amperaje (A)': 'Ingrese amperaje',
      'Frecuencia (Hz)': '0 - 61',
      'RPM Motor (rpm)': '0 - 1850',
      'Presión Succión Bomba (bar)': '-0.6 - 2',
      'Presión Descarga Bomba (bar)': '0.5 - 2',
      'Temperatura Motor (°C)': '0 - 120',
      'P. Entrada Condensador (bar)': 'mín. 0',
      'P. Salida Condensador (bar)': 'mín. 0',
      'Temperatura Succión (°C)': 'mín. -50',
      'Temperatura Descarga (°C)': '-5 - 150',
      'Temperatura Planta Vegetales (°C)': '0.1 - 40',
      'Temperatura Planta Carnes (°C)': 'mín. -20',
      'Temperatura Local Vegetales (°C)': '0 - 50',
      'Temperatura Local Carnes (°C)': 'mín. -50',
    };

    return hints[titulo] ?? 'Ingrese valor';
  }

  (num, num)? _getLimitesRango(String titulo) {
    final rangos = {
      'P. Succión (bar)': (-5, 10),
      'P. Descarga (bar)': (8, 23),
      'Frecuencia (Hz)': (0, 61),
      'RPM Motor (rpm)': (0, 1850),
      'Presión Succión Bomba (bar)': (-0.6, 2),
      'Presión Descarga Bomba (bar)': (0.5, 2),
      'Temperatura Motor (°C)': (0, 120),
      'Temperatura Descarga (°C)': (-5, 150),
      'Temperatura Planta Vegetales (°C)': (0.1, 40),
      'Temperatura Local Vegetales (°C)': (0, 50),
    };

    return rangos[titulo];
  }

  bool _esCampoRequerido(String titulo) {
    final requeridos = [
      'P. Succión (bar)',
      'P. Descarga (bar)',
      'Amperaje (A)',
      'Frecuencia (Hz)',
      'RPM Motor (rpm)',
      'Presión Succión Bomba (bar)',
      'Presión Descarga Bomba (bar)',
      'Temperatura Motor (°C)',
      'P. Entrada Condensador (bar)',
      'P. Salida Condensador (bar)',
      'Temperatura Succión (°C)',
      'Temperatura Descarga (°C)',
      'Temperatura Planta Vegetales (°C)',
      'Temperatura Planta Carnes (°C)',
      'Temperatura Local Vegetales (°C)',
      'Temperatura Local Carnes (°C)',
    ];

    return requeridos.contains(titulo);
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
              onPressed: _guardarLectura,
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

  void _guardarLectura() {
    if (_formKey.currentState!.validate()) {
      if (horaSeleccionada == null) {
        _mostrarError('Seleccione una hora de ronda');
        return;
      }

      if (condicionUnidad == null) {
        _mostrarError('Seleccione una condición de unidad');
        return;
      }

      // Validar campos requeridos
      for (var entry in ctrls.entries) {
        if (_esCampoRequerido(entry.key) &&
            (entry.value.text.isEmpty || entry.value.text.trim().isEmpty)) {
          _mostrarError('Complete el campo: ${entry.key}');
          return;
        }
      }

      // Preparar datos para guardar
      final datos = {
        'id_equipo': widget.idEquipo,
        'nombre_equipo': widget.nombreEquipo,
        'hora_ronda': horaSeleccionada,
        'condicion_unidad': condicionUnidad,
        'sgi': sgiSeleccionado,
        'ogi': ogiSeleccionado,
        'fecha_hora': DateTime.now().toIso8601String(),
        'supervisor': widget.usuario.nombreConRango,
        'zona_horaria': widget.zonaHoraria['code'],
        'estado_buque': widget.estadoBuque,
        'observaciones': obsCtrl.text,
        'nivel_aceite': nivelAceiteCompresor,
        'nivel_refrigerante': nivelRefrigeranteAcumulador,
        'mirilla_liquido': estadoMirillaLiquido,
      };

      // Agregar todos los valores de los campos
      for (var entry in ctrls.entries) {
        final clave = entry.key
            .replaceAll(' ', '_')
            .replaceAll('(', '')
            .replaceAll(')', '')
            .replaceAll('.', '')
            .replaceAll('°', '')
            .toLowerCase();
        datos[clave] = entry.value.text;
      }

      // Aquí iría la lógica para guardar en la base de datos
      print('Guardando datos del compresor frigorífico:');
      print(datos);

      _mostrarExito();
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: errorRed,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _mostrarExito() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lectura guardada para ${widget.nombreEquipo}'),
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 2200), () {
      Navigator.pop(context);
    });
  }
}
