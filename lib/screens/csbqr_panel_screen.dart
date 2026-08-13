import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CsbqrPanelScreen extends StatelessWidget {
  const CsbqrPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Panel de Control CSBQR",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            "Comité de Seguridad Biológica, Química y Radiactiva - ULima",
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // KPIs
          Row(
            children: [
              Expanded(
                child: _buildKpiCard("Alertas Activas", "2", AppColors.hazardRed),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard("En Evaluación", "1", AppColors.warningAmber),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard("Cumplimiento", "98.5%", AppColors.successGreen),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Escalamientos Pendientes
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.report_problem, color: AppColors.warningAmber, size: 20),
                      SizedBox(width: 8),
                      Text("Casos Escalados para Confirmación CSBQR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildEscalationTile(
                    "Muestra sin rotular en Reactor B",
                    "Lab. Operaciones Unitarias · Ing. Ramírez",
                    "Confianza BAJA - Requiere Espectroscopía FTIR",
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Distribución por Categoría
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Distribución de RESPEL por Categoría", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 16),
                  _buildCategoryBar("Metales Pesados", 0.45, "45% (11.2 kg)", AppColors.warningAmber),
                  const SizedBox(height: 8),
                  _buildCategoryBar("Ácidos Corrosivos", 0.30, "30% (7.4 kg)", AppColors.hazardRed),
                  const SizedBox(height: 8),
                  _buildCategoryBar("Bases Corrosivas", 0.15, "15% (3.7 kg)", AppColors.primaryNavy),
                  const SizedBox(height: 8),
                  _buildCategoryBar("Solventes Inflamables", 0.10, "10% (2.5 kg)", AppColors.primaryOrange),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildEscalationTile(String title, String subtitle, String detail) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningAmberLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.warningAmber)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text("⚠️ $detail", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.hazardRed)),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(String name, double percentage, String label, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey.shade200,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
