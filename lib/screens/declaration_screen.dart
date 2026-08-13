import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DeclarationScreen extends StatelessWidget {
  const DeclarationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Declaración del Período",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            "Residuos acumulados para envío oficial a SUNAT / MINAM",
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Botones Exportar
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Generando Formato Oficial de Declaración Excel 2026 con fotos insertadas...")),
              );
            },
            icon: const Icon(Icons.table_chart),
            label: const Text("Generar Excel Oficial (2026/v3)"),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Generando Formato de Traslado Interno...")),
              );
            },
            icon: const Icon(Icons.local_shipping),
            label: const Text("Generar Formato de Traslado"),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryNavy,
              side: const BorderSide(color: AppColors.primaryNavy),
            ),
          ),

          const SizedBox(height: 20),

          // Tarjeta Resumen Total
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem("Total Residuos", "12"),
                  _buildSummaryItem("Total Peso Neto", "24.8 kg"),
                  _buildSummaryItem("Categorías", "5"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Tabla Acumulada
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Residuos Registrados en el Período", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  _buildDeclarationRow("11/08/2026", "Sulfato de cobre con hierro", "Metales pesados", "2.40 kg"),
                  const Divider(),
                  _buildDeclarationRow("10/08/2026", "Ácido sulfúrico al 5%", "Ácidos corrosivos", "1.80 kg"),
                  const Divider(),
                  _buildDeclarationRow("08/08/2026", "Hidróxido de sodio al 10%", "Bases corrosivas", "3.20 kg"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
      ],
    );
  }

  Widget _buildDeclarationRow(String date, String name, String category, String weight) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                Text("$date · $category", style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(weight, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryOrange)),
        ],
      ),
    );
  }
}
