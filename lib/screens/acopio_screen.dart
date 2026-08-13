import 'package:flutter/material.dart';
import '../models/waste_models.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class AcopioScreen extends StatefulWidget {
  const AcopioScreen({super.key});

  @override
  State<AcopioScreen> createState() => _AcopioScreenState();
}

class _AcopioScreenState extends State<AcopioScreen> {
  /// Código de residuo → grupo de compatibilidad de los envases seleccionados.
  final Map<String, String> _residuosSeleccionados = {};

  /// Declaraciones persistidas en el backend. Antes esta pantalla evaluaba la
  /// compatibilidad contra un catálogo escrito en la app, de modo que el
  /// veredicto no describía lo que había realmente en el laboratorio.
  List<DeclaracionResumen> _declaraciones = [];

  bool _isLoading = false;
  bool _cargandoDeclaraciones = true;
  ResultadoCompatibilidad? _veredicto;
  String? _error;
  String? _errorCarga;

  @override
  void initState() {
    super.initState();
    _cargarDeclaraciones();
  }

  Future<void> _cargarDeclaraciones() async {
    setState(() {
      _cargandoDeclaraciones = true;
      _errorCarga = null;
    });

    try {
      // Un residuo ya dispuesto salió del campus y no puede estar en bandeja.
      final registros = await ApiService.obtenerDeclaraciones();
      if (!mounted) return;
      setState(() {
        _declaraciones = registros
            .where((declaracion) => declaracion.estado != 'DISPUESTO')
            .toList();
        _residuosSeleccionados.removeWhere(
          (codigo, _) => !_declaraciones.any((d) => d.idResiduo == codigo),
        );
        _veredicto = null;
        _cargandoDeclaraciones = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorCarga = 'No se pudieron cargar las declaraciones: $error';
        _cargandoDeclaraciones = false;
      });
    }
  }

  Future<void> _verificar() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final grupos = _residuosSeleccionados.values.toList();
      final res = await ApiService.verificarAcopio(grupos);
      if (!mounted) return;
      setState(() {
        _veredicto = res;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo verificar la compatibilidad: $error';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Verificador de Compatibilidad en Acopio",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: "Recargar declaraciones",
                onPressed: _cargandoDeclaraciones ? null : _cargarDeclaraciones,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            "Selecciona los envases que deseas colocar en la misma bandeja o estante para evaluar incompatibilidad química.",
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Lista de residuos declarados y aún presentes en el campus.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _cargandoDeclaraciones
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _errorCarga != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            _errorCarga!,
                            style: const TextStyle(color: AppColors.hazardRed, fontSize: 12),
                          ),
                        )
                      : _declaraciones.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                "No hay residuos declarados disponibles para acopio.",
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            )
                          : Column(
                              children: _declaraciones.map((declaracion) {
                                final isChecked =
                                    _residuosSeleccionados.containsKey(declaracion.idResiduo);
                                return CheckboxListTile(
                                  title: Text(
                                    declaracion.etiqueta,
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    "${declaracion.idResiduo} · ${declaracion.cantidad.toStringAsFixed(2)} ${declaracion.unidad}"
                                    "${declaracion.escalarCsbqr ? ' · Escalado al CSBQR' : ''}",
                                    style: const TextStyle(
                                        fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  value: isChecked,
                                  activeColor: AppColors.primaryOrange,
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        _residuosSeleccionados[declaracion.idResiduo] =
                                            declaracion.grupoCompatibilidad;
                                      } else {
                                        _residuosSeleccionados.remove(declaracion.idResiduo);
                                      }
                                      _veredicto = null;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
            ),
          ),

          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: _residuosSeleccionados.isEmpty || _isLoading ? null : _verificar,
            icon: _isLoading 
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.shield),
            label: Text(_isLoading ? "Verificando..." : "Verificar Compatibilidad"),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.hazardRed, fontSize: 12),
            ),
          ],

          const SizedBox(height: 16),

          // Panel de Veredicto
          if (_veredicto != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _veredicto!.veredicto == "NUNCA"
                    ? AppColors.hazardRedLight
                    : (_veredicto!.veredicto == "COMPATIBLE" ? AppColors.successGreenLight : AppColors.warningAmberLight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _veredicto!.veredicto == "NUNCA"
                      ? AppColors.hazardRed
                      : (_veredicto!.veredicto == "COMPATIBLE" ? AppColors.successGreen : AppColors.warningAmber),
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _veredicto!.veredicto == "NUNCA" ? Icons.cancel : Icons.check_circle,
                        color: _veredicto!.veredicto == "NUNCA" ? AppColors.hazardRed : AppColors.successGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "VEREDICTO: ${_veredicto!.veredicto}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _veredicto!.veredicto == "NUNCA" ? AppColors.hazardRed : AppColors.successGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_veredicto!.veredicto == "NUNCA" && _veredicto!.conflictos != null) ...[
                    ..._veredicto!.conflictos!.map((c) => Text(
                          "🚫 ${c['a']} + ${c['b']}: ${c['razon']}",
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.hazardRed),
                        )),
                  ] else ...[
                    Text(
                      _veredicto!.razon ?? "Residuos compatibles bajo supervisión.",
                      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
