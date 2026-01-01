// motor_generador_form_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simonbolivar/data/database_helper.dart';
import '../../data/user_dto.dart';

class MotorGeneradorFormPage extends StatefulWidget {
  final String idEquipo;
  final String nombreEquipo;
  final UserDto usuario;
  final Map<String, dynamic> zonaHoraria;
  final String estadoBuque;
  final int? numeroGenerador; // Opcional: para identificar el número (1, 2, 3)

  const MotorGeneradorFormPage({
    super.key,
    required this.idEquipo,
    required this.nombreEquipo,
    required this.usuario,
    required this.zonaHoraria,
    required this.estadoBuque,
    this.numeroGenerador,
  });

  @override
  State<MotorGeneradorFormPage> createState() => _MotorGeneradorFormPageState();
}

class _MotorGeneradorFormPageState extends State<MotorGeneradorFormPage> {
  final _formKey = GlobalKey<FormState>();

  // 🎨 COLORES DEL PROTOTIPO
  static const Color primaryBlue = Color(0xFF1F4FB2);
  static Color get secondaryBlue => Color(0xFF4F6CC6);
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

  // ✅ CONTROLADORES ESPECÍFICOS PARA MOTOR GENERADOR
  final Map<String, TextEditingController> ctrls = {
    // Parámetros Generador (Frecuencia y Potencia)
    'Frecuencia (Hz)': TextEditingController(),
    'Potencia (kW)': TextEditingController(),

    // Voltajes (Línea A, B, C)
    'Voltaje Línea A (V)': TextEditingController(),
    'Voltaje Línea B (V)': TextEditingController(),
    'Voltaje Línea C (V)': TextEditingController(),

    // Amperajes (Línea A, B, C)
    'Amperaje Línea A (A)': TextEditingController(),
    'Amperaje Línea B (A)': TextEditingController(),
    'Amperaje Línea C (A)': TextEditingController(),

    // Parámetros del Motor Generador
    'RPM': TextEditingController(),
    'TRIM': TextEditingController(),
    'Consumo (L/h)': TextEditingController(),
    'Carga (%)': TextEditingController(),
    'Exhosto (°C)': TextEditingController(),
    'T. Refrigerante (°C)': TextEditingController(),
    'P. Lubricante (kPa)': TextEditingController(),
    'P. Refrigerante (kPa)': TextEditingController(),
    'T. Lubricante (°C)': TextEditingController(),
    'T. Combustible (°C)': TextEditingController(),
    'P. Combustible (kPa)': TextEditingController(),
    'Voltaje Batería (V)': TextEditingController(),

    // Agua de Mar
    'T. Entrada Agua de Mar (°C)': TextEditingController(),
    'P. Entrada Agua de Mar (psi)': TextEditingController(),
    'T. Salida Agua de Mar (°C)': TextEditingController(),
    'P. Salida Agua de Mar (psi)': TextEditingController(),
  };

  final obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    horaActual = now.hour;
    _cargarSupervisores();
    _cargarNombreGenerador();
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

  void _cargarNombreGenerador() {
    // Si el equipo se llama "Motor Generador #1", etc.
    // Podemos extraer el número para mostrar
    if (widget.numeroGenerador != null) {
      print("Generador #${widget.numeroGenerador}");
    }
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
    ],
    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'Seleccione una condición';
      }
      return null;
    },
    onChanged: (v) => setState(() => condicionUnidad = v),
  );

  Widget _buildTechnicalFields() => Column(
    children: _ctrls.entries.map((entry) {
      final titulo = entry.key;
      final controller = entry.value;

      final rango = _getRangoParaCampo(titulo);
      final esRequerido = _esCampoRequerido(titulo);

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
                      color: Colors.red,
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
                        return 'Este campo es requerido';
                      }
                      return null;
                    }
                  : null,
              decoration: InputDecoration(
                hintText: _getHintParaCampo(titulo),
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
                errorStyle: TextStyle(color: Colors.red[300], fontSize: 10),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                'Rango normal: $rango',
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
      // Parámetros Generador
      'Frecuencia (Hz)': '55 - 65 Hz',
      'Potencia (kW)': 'Depende del generador',

      // Voltajes
      'Voltaje Línea A (V)': 'Según especificación',
      'Voltaje Línea B (V)': 'Según especificación',
      'Voltaje Línea C (V)': 'Según especificación',

      // Amperajes
      'Amperaje Línea A (A)': 'Según especificación',
      'Amperaje Línea B (A)': 'Según especificación',
      'Amperaje Línea C (A)': 'Según especificación',

      // Parámetros del Motor
      'RPM': '0 - 2400 rpm',
      'TRIM': 'Ajuste manual',
      'Consumo (L/h)': '0 - 180 L/h',
      'Carga (%)': '0 - 100 %',
      'Exhosto (°C)': '0 - 800 °C',
      'T. Refrigerante (°C)': '0 - 120 °C',
      'P. Lubricante (kPa)': '0 - 900 kPa',
      'P. Refrigerante (kPa)': '0 - 250 kPa',
      'T. Lubricante (°C)': '0 - 120 °C',
      'T. Combustible (°C)': '0 - 120 °C',
      'P. Combustible (kPa)': '0 - 1000 kPa',
      'Voltaje Batería (V)': '0 - 30 V',

      // Agua de Mar
      'T. Entrada Agua de Mar (°C)': '-5 - 100 °C',
      'P. Entrada Agua de Mar (psi)': '-3 - 2 psi',
      'T. Salida Agua de Mar (°C)': '0 - 100 °C',
      'P. Salida Agua de Mar (psi)': '0 - 20 psi',
    };

    return rangos[titulo] ?? 'Ingrese valor';
  }

  String _getHintParaCampo(String titulo) {
    final hints = {
      'Horas Generador (hrs)': '0 - 999999',
      'Frecuencia (Hz)': '58 - 62',
      'Potencia (kW)': '0 - 2000',
      'Voltaje L1 (V)': '380 - 460',
      'Voltaje L2 (V)': '380 - 460',
      'Voltaje L3 (V)': '380 - 460',
      'Amperaje L1 (A)': '0 - 1000',
      'Amperaje L2 (A)': '0 - 1000',
      'Amperaje L3 (A)': '0 - 1000',
    };

    return hints[titulo] ?? 'Ingrese valor';
  }

  bool _esCampoRequerido(String titulo) {
    final requeridos = [
      'Horas Generador (hrs)',
      'Frecuencia (Hz)',
      'Potencia (kW)',
      'Voltaje L1 (V)',
      'Voltaje L2 (V)',
      'Voltaje L3 (V)',
      'Amperaje L1 (A)',
      'Amperaje L2 (A)',
      'Amperaje L3 (A)',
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
    if (_formKey.currentState!.validate() && _validarCamposObligatorios()) {
      // Validar hora seleccionada
      if (horaSeleccionada == null) {
        _mostrarError('Seleccione una hora de ronda');
        return;
      }

      // Validar condición unidad
      if (condicionUnidad == null) {
        _mostrarError('Seleccione una condición de unidad');
        return;
      }

      // Aquí iría la lógica para guardar en la base de datos
      print('Guardando lectura del motor generador: ${widget.nombreEquipo}');
      print('Hora: $horaSeleccionada');
      print('Condición: $condicionUnidad');
      print('SGI: $sgiSeleccionado');
      print('OGI: $ogiSeleccionado');

      // Mostrar éxito y regresar
      _mostrarExito();
    }
  }

  bool _validarCamposObligatorios() {
    for (var entry in ctrls.entries) {
      if (_esCampoRequerido(entry.key) &&
          (entry.value.text.isEmpty || entry.value.text.trim().isEmpty)) {
        return false;
      }
    }
    return true;
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _mostrarExito() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Lectura guardada exitosamente para ${widget.nombreEquipo}',
        ),
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 2200), () {
      Navigator.pop(context);
    });
  }

  Map<String, TextEditingController> get _ctrls => ctrls;
}
