import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/waste_models.dart';
import '../theme/app_theme.dart';

class ResultScreen extends StatelessWidget {
  final ResultadoClasificacion result;
  final VoidCallback onGoToLabel;
  final VoidCallback onGoToDeclaration;

  const ResultScreen({
    super.key,
    required this.result,
    required this.onGoToLabel,
    required this.onGoToDeclaration,
  });

  /// El backend emite Alto, Medio y Bajo. Una categoría deducida de los insumos
  /// llega como Medio y no debe presentarse ni tan segura como una declarada
  /// explícitamente ni tan incierta como una sin identificar.
  static Color _colorConfianza(String confianza) {
    switch (confianza) {
      case "Alto":
        return AppColors.successGreen;
      case "Medio":
        return AppColors.warningAmber;
      default:
        return AppColors.hazardRed;
    }
  }

  static int _barrasConfianza(String confianza) {
    switch (confianza) {
      case "Alto":
        return 3;
      case "Medio":
        return 2;
      default:
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Variante de Riesgo: No Identificado
          if (result.escalarCsbqr) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warningAmberLight,
                borderRadius: BorderRadius.circular(12),
                border: const Border(left: BorderSide(color: AppColors.warningAmber, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.warningAmber),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Aísla este envase y no lo muevas. Requiere confirmación del CSBQR",
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.warningAmber, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Notificación de emergencia enviada al Comité CSBQR.")),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.warningAmber,
                      minimumSize: const Size(140, 36),
                    ),
                    child: const Text("Avisar al CSBQR", style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Encabezado Nombre Normalizado + Medidor de Confianza
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.nombreNormalizado,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Medidor de Confianza: ${result.confianza.toUpperCase()}",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _colorConfianza(result.confianza),
                        ),
                      ),
                      Row(
                        children: List.generate(3, (index) {
                          // Tres barras: 3 llenas en Alto, 2 en Medio, 1 en Bajo.
                          final llenas = _barrasConfianza(result.confianza);
                          return Container(
                            margin: const EdgeInsets.only(left: 3),
                            width: 16,
                            height: 8,
                            decoration: BoxDecoration(
                              color: index < llenas
                                  ? _colorConfianza(result.confianza)
                                  : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Bloque 1: Sobre este residuo (Fondo Naranja Claro)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softOrangeBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "SOBRE ESTE RESIDUO",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryOrange,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result.narrativa,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Bloque 2: Incompatibilidad Destacada en Rojo
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.hazardRedLight,
              borderRadius: BorderRadius.circular(12),
              border: const Border(left: BorderSide(color: AppColors.hazardRed, width: 4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.gpp_bad, color: AppColors.hazardRed, size: 20),
                    SizedBox(width: 6),
                    Text(
                      "NO MEZCLAR CON",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.hazardRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: result.noMezclarCon.map((item) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.hazardRed,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Bloque 3: Para la Declaración
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Para la declaración", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: "${result.nombreNormalizado} - ${result.claseDeclaracionSunat} (${result.cantidad} ${result.unidad})"));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Datos copiados al portapapeles.")),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 14, color: AppColors.primaryOrange),
                        label: const Text("Copiar todo", style: TextStyle(fontSize: 12, color: AppColors.primaryOrange)),
                      ),
                    ],
                  ),
                  const Divider(),
                  _buildDataRow("Categoría interna", result.categoriaNombre),
                  _buildDataRow("Clasificación SUNAT", result.claseDeclaracionSunat),
                  _buildDataRow("Clase Basilea", result.claseBasilea),
                  _buildDataRow("Cantidad declarada", "${result.cantidad.toStringAsFixed(2)} ${result.unidad}"),
                  _buildDataRow("Envase recomendado", result.envaseRecomendado),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Botones Inferiores
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onGoToLabel,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
                  child: const Text("Ver etiqueta (10×15cm)", style: TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onGoToDeclaration,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                  child: const Text("Añadir a la declaración", style: TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
            ),
          ),
        ],
      ),
    );
  }
}
