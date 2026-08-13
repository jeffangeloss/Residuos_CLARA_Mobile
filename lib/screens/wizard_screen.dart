import 'package:flutter/material.dart';
import '../models/waste_models.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class WizardScreen extends StatefulWidget {
  final Function(ResultadoClasificacion result) onClassificationDone;

  const WizardScreen({super.key, required this.onClassificationDone});

  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  int _activeStep = 1; // 1..4

  // Form State
  String _dependencia = "Ingeniería Industrial";
  String _laboratorio = "Química General";
  String _actividad = "Recuperación redox de cobre metálico";
  String _origen = "Académico";
  String _responsable = "Lic. Álvarez";
  // La fecha arranca en el día actual. Estaba fija en una constante, así que
  // toda declaración móvil se sellaba con la misma fecha independientemente de
  // cuándo se generó el residuo.
  String _fecha = DateTime.now().toIso8601String().split("T").first;
  String _descripcion = "Reacción de desplazamiento redox: el hierro desplaza al cobre del sulfato de cobre(II).";

  // Insumos
  final TextEditingController _insumoController = TextEditingController();
  final List<String> _insumos = [
    "sulfato de cobre(II) 1.0 mol/L",
    "hierro en polvo"
  ];

  // Switches
  bool _esPunzocortante = false;
  bool _esBiologico = false;
  bool _desconocido = false;

  // Paso 3
  String _estadoFisico = "Líquido";
  double _pesoBrutoG = 2600.0;
  double _taraG = 200.0;
  double? _ph = 3.5;
  bool _fotoAdjunta = true;
  bool _isLoading = false;

  double get _pesoNetoG => (_pesoBrutoG - _taraG).clamp(0, double.infinity);
  double get _pesoNetoKg => _pesoNetoG / 1000.0;

  final List<String> _dependenciasList = [
    "Ingeniería Industrial",
    "Ingeniería de Sistemas",
    "Arquitectura",
    "Medicina Humanitaria"
  ];

  final Map<String, List<String>> _laboratoriosMap = {
    "Ingeniería Industrial": [
      "Química General",
      "Química Analítica",
      "Operaciones Unitarias",
      "Procesos Industriales"
    ],
    "Ingeniería de Sistemas": ["Hardware & Robótica", "IoT Lab"],
    "Arquitectura": ["Taller de Maquetas", "Materiales"],
    "Medicina Humanitaria": ["Tópico Principal", "Microbiología"]
  };

  void _addInsumo() {
    if (_insumoController.text.trim().isNotEmpty) {
      setState(() {
        _insumos.add(_insumoController.text.trim());
        _insumoController.clear();
      });
    }
  }

  void _removeInsumo(int index) {
    setState(() {
      _insumos.removeAt(index);
    });
  }

  Future<void> _handleClasificar() async {
    setState(() => _isLoading = true);

    final req = EntradaResiduo(
      dependencia: _dependencia,
      laboratorio: _laboratorio,
      actividad: _actividad,
      origen: _origen,
      responsable: _responsable,
      fecha: _fecha,
      descripcion: _descripcion,
      insumos: _insumos,
      estadoFisico: _estadoFisico,
      pesoBrutoG: _pesoBrutoG,
      taraG: _taraG,
      ph: _ph,
      esPunzocortante: _esPunzocortante,
      esBiologico: _esBiologico,
      desconocido: _desconocido,
    );

    try {
      final resultado = await ApiService.clasificarResiduo(req);
      if (!mounted) return;
      setState(() => _isLoading = false);
      widget.onClassificationDone(resultado);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo clasificar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stepper Superior
          _buildStepperHeader(),
          const SizedBox(height: 16),

          if (_activeStep == 1) _buildPaso1(),
          if (_activeStep == 2) _buildPaso2(),
          if (_activeStep == 3) _buildPaso3(),
          if (_activeStep == 4) _buildPaso4(),
        ],
      ),
    );
  }

  Widget _buildStepperHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStepCircle(1, "Actividad"),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
            _buildStepCircle(2, "Composición"),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
            _buildStepCircle(3, "Cantidad"),
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
            _buildStepCircle(4, "Revisión"),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCircle(int step, String title) {
    final isActive = _activeStep == step;
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isActive ? AppColors.primaryOrange : Colors.grey.shade300,
          child: Text(
            "$step",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : Colors.black54,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? AppColors.primaryOrange : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPaso1() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paso 1: Origen y Actividad", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),

            // Dependencia
            const Text("Dependencia", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: _dependencia,
              items: _dependenciasList.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _dependencia = val;
                    _laboratorio = _laboratoriosMap[val]?.first ?? "Química General";
                  });
                }
              },
            ),
            const SizedBox(height: 12),

            // Laboratorio
            const Text("Laboratorio / Tópico", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: _laboratorio,
              items: (_laboratoriosMap[_dependencia] ?? ["Química General"])
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _laboratorio = val);
              },
            ),
            const SizedBox(height: 12),

            // Responsable
            const Text("Responsable", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _responsable,
              onChanged: (val) => setState(() => _responsable = val),
            ),
            const SizedBox(height: 12),

            // Fecha de generación. Antes estaba fija en el código, de modo que
            // toda declaración hecha desde el móvil se sellaba con la misma
            // fecha y quedaba fuera del período real en la declaración mensual.
            const Text("Fecha de generación", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () async {
                final actual = DateTime.tryParse(_fecha) ?? DateTime.now();
                final elegida = await showDatePicker(
                  context: context,
                  initialDate: actual,
                  firstDate: DateTime(actual.year - 2),
                  lastDate: DateTime(actual.year + 2),
                );
                if (elegida != null) {
                  setState(() {
                    _fecha = elegida.toIso8601String().split("T").first;
                  });
                }
              },
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Align(
                alignment: Alignment.centerLeft,
                child: Text(_fecha),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                alignment: Alignment.centerLeft,
              ),
            ),
            const SizedBox(height: 12),

            // Origen Toggle
            const Text("Origen de la generación", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _origen = "Académico"),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _origen == "Académico" ? AppColors.softOrangeBg : Colors.white,
                      side: BorderSide(
                        color: _origen == "Académico" ? AppColors.primaryOrange : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      "Académico",
                      style: TextStyle(
                        color: _origen == "Académico" ? AppColors.primaryOrange : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _origen = "Proyecto"),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _origen == "Proyecto" ? AppColors.softOrangeBg : Colors.white,
                      side: BorderSide(
                        color: _origen == "Proyecto" ? AppColors.primaryOrange : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      "Proyecto",
                      style: TextStyle(
                        color: _origen == "Proyecto" ? AppColors.primaryOrange : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Nombre Actividad
            const Text("Nombre de la actividad", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _actividad,
              onChanged: (val) => _actividad = val,
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => setState(() => _activeStep = 2),
              child: const Text("Continuar a Composición"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaso2() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paso 2: Composición del Residuo", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),

            const Text("¿Qué hiciste?", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _descripcion,
              maxLines: 3,
              onChanged: (val) => _descripcion = val,
            ),
            const SizedBox(height: 16),

            // Insumos en Fichas
            const Text("Insumos usados", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _insumoController,
                    decoration: const InputDecoration(
                      hintText: "Ej. Ácido Sulfúrico 98%",
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addInsumo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    minimumSize: const Size(80, 48),
                  ),
                  child: const Text("Agregar"),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              children: List.generate(_insumos.length, (index) {
                return Chip(
                  backgroundColor: AppColors.softOrangeBg,
                  side: const BorderSide(color: AppColors.primaryOrange, width: 0.5),
                  label: Text(_insumos[index], style: const TextStyle(color: AppColors.primaryOrange, fontSize: 12)),
                  deleteIcon: const Icon(Icons.close, size: 16, color: AppColors.primaryOrange),
                  onDeleted: () => _removeInsumo(index),
                );
              }),
            ),

            const SizedBox(height: 16),
            const Divider(),

            // Switch Punzocortantes & Biológico
            CheckboxListTile(
              title: const Text("Contiene punzocortantes", style: TextStyle(fontSize: 13)),
              value: _esPunzocortante,
              activeColor: AppColors.primaryOrange,
              onChanged: (val) => setState(() => _esPunzocortante = val ?? false),
            ),
            CheckboxListTile(
              title: const Text("Contiene material biológico", style: TextStyle(fontSize: 13)),
              value: _esBiologico,
              activeColor: AppColors.primaryOrange,
              onChanged: (val) => setState(() => _esBiologico = val ?? false),
            ),

            // Switch Contingencia (Ámbar)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningAmberLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.warningAmber.withValues(alpha: 0.5)),
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  "⚠️ No sé qué contiene / Composición desconocida",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.warningAmber),
                ),
                value: _desconocido,
                activeColor: AppColors.warningAmber,
                onChanged: (val) => setState(() => _desconocido = val ?? false),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _activeStep = 1),
                    child: const Text("Atrás"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => setState(() => _activeStep = 3),
                    child: const Text("Continuar a Cantidad"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaso3() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paso 3: Cantidad y Envase", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),

            // Estado físico. Los valores son los que acepta el backend; enviar
            // otro produce un 422.
            const Text("Estado físico", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: _estadoFisico,
              items: const ["Líquido", "Sólido", "Gel / Lodo"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _estadoFisico = val);
              },
            ),
            const SizedBox(height: 12),

            // Peso Bruto
            const Text("Peso Bruto Medido (g)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _pesoBrutoG.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              onChanged: (val) => setState(() => _pesoBrutoG = double.tryParse(val) ?? 0),
            ),
            const SizedBox(height: 4),
            Text(
              "Peso Neto Calculado: ${_pesoNetoKg.toStringAsFixed(2)} kg (Fórmula: Bruto − Tara)",
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
            ),
            const SizedBox(height: 12),

            // Tara
            const Text("Tara del Envase (g)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _taraG.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              onChanged: (val) => setState(() => _taraG = double.tryParse(val) ?? 0),
            ),
            const SizedBox(height: 12),

            // pH opcional. El backend solo admite el rango 0–14.
            const Text("pH (opcional)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: _ph?.toString() ?? "",
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(hintText: "Dejar vacío si no se midió"),
              onChanged: (val) => setState(
                () => _ph = val.trim().isEmpty ? null : double.tryParse(val.trim()),
              ),
            ),
            const SizedBox(height: 16),

            // Subida de foto
            OutlinedButton.icon(
              onPressed: () => setState(() => _fotoAdjunta = !_fotoAdjunta),
              icon: Icon(
                _fotoAdjunta ? Icons.check_circle : Icons.camera_alt,
                color: _fotoAdjunta ? AppColors.successGreen : AppColors.primaryOrange,
              ),
              label: Text(
                _fotoAdjunta ? "✓ Foto adjuntada (envase.jpg)" : "Tomar o adjuntar foto del envase",
                style: TextStyle(
                  color: _fotoAdjunta ? AppColors.successGreen : AppColors.primaryOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: AppColors.softOrangeBg,
                side: const BorderSide(color: AppColors.primaryOrange),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _activeStep = 2),
                    child: const Text("Atrás"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => setState(() => _activeStep = 4),
                    child: const Text("Ir a Revisión"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaso4() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paso 4: Revisión del Registro", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Laboratorio", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              subtitle: Text("$_laboratorio ($_dependencia)", style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: TextButton(onPressed: () => setState(() => _activeStep = 1), child: const Text("Editar")),
            ),
            const Divider(),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Composición", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              subtitle: Text(_insumos.join(", "), style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: TextButton(onPressed: () => setState(() => _activeStep = 2), child: const Text("Editar")),
            ),
            const Divider(),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Cantidad Neto", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              subtitle: Text("${_pesoNetoKg.toStringAsFixed(2)} kg (${_pesoBrutoG.toInt()}g bruto)", style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: TextButton(onPressed: () => setState(() => _activeStep = 3), child: const Text("Editar")),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _handleClasificar,
              icon: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: Text(_isLoading ? "Clasificando..." : "Clasificar Residuo"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
