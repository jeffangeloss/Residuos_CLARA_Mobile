import 'package:flutter/material.dart';
import '../models/waste_models.dart';
import '../theme/app_theme.dart';

class LabelScreen extends StatelessWidget {
  final ResultadoClasificacion? result;

  const LabelScreen({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final res = result ??
        ResultadoClasificacion(
          idResiduo: "RES-2400-001",
          nombreNormalizado: "Solución residual de sulfato de hierro(II) con trazas de cobre(II)",
          categoriaId: "metales-pesados",
          categoriaNombre: "Residuos con metales pesados",
          caracteristicaPrincipal: "Tóxico",
          claseDeclaracionSunat: "Sustancias tóxicas e infecciosas",
          claseBasilea: "H11 / H12",
          grupoCompatibilidad: "TÓXICO-METAL",
          noMezclarCon: ["ácidos concentrados", "cianuros"],
          envaseRecomendado: "Frasco hermético con contención secundaria",
          pesoNetoG: 2400.0,
          cantidad: 2.4,
          unidad: "Kg",
          modoMedicion: "pesaje",
          confianza: "Alto",
          observaciones: ["Llenar como máximo al 75%"],
          pictogramasGhs: ["calavera", "medio-ambiente"],
          escalarCsbqr: false,
          narrativa: "Solución catalogada con riesgo ambiental.",
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            "Vista previa de etiqueta oficial (10×15 cm)",
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // CONTENEDOR VISTA PREVIA DE ETIQUETA (300 x 450 px aspect 10x15cm)
          Center(
            child: Container(
              width: 300,
              height: 440,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryOrange, width: 4),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Franja Superior Naranja
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    color: AppColors.primaryOrange,
                    child: const Text(
                      "RESIDUO PELIGROSO",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Campos Subrayados
                  _buildUnderlinedRow("Riesgo:", res.caracteristicaPrincipal),
                  _buildUnderlinedRow("Nombre:", res.nombreNormalizado, isBold: true),
                  _buildUnderlinedRow("Categoría:", res.categoriaNombre),
                  _buildUnderlinedRow("Lab/Tópico:", "Química General (Ing. Ind.)"),
                  _buildUnderlinedRow("Fecha:", "12/08/2026"),
                  _buildUnderlinedRow("Responsable:", "Lic. Álvarez"),
                  _buildUnderlinedRow("Cantidad:", "${res.cantidad.toStringAsFixed(2)} ${res.unidad}"),
                  _buildUnderlinedRow("Código Basilea:", res.claseBasilea),

                  const Spacer(),

                  // Fila Inferior: Pictogramas GHS + QR Code
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Rombo Pictogramas GHS
                      Row(
                        children: [
                          _buildGhsDiamond("☠️", Colors.red),
                          const SizedBox(width: 6),
                          _buildGhsDiamond("☣️", Colors.red),
                        ],
                      ),

                      // Simulación de Código QR
                      Container(
                        width: 54,
                        height: 54,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: const Center(
                          child: Icon(Icons.qr_code_2, size: 44, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Botones Imprimir
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Enviando orden a la impresora térmica de etiquetas RESPEL...")),
              );
            },
            icon: const Icon(Icons.print),
            label: const Text("Imprimir Etiqueta (10×15cm)"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnderlinedRow(String label, String value, {bool isBold = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: RichText(
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: const TextStyle(fontSize: 11, color: Colors.black87),
          children: [
            TextSpan(text: "$label ", style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(
              text: value,
              style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGhsDiamond(String symbol, Color borderColor) {
    return Transform.rotate(
      angle: 0.785398, // 45 grados rotado
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Transform.rotate(
          angle: -0.785398, // Rotación inversa para el icono
          child: Center(
            child: Text(symbol, style: const TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
  }
}
