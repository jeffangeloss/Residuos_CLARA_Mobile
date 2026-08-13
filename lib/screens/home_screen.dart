import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final Function(int screenIndex) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Botón Principal Naranja A Todo Ancho
          ElevatedButton.icon(
            onPressed: () => onNavigate(1), // Ir al Asistente
            icon: const Icon(Icons.add_circle_outline, size: 24),
            label: const Text(
              "Declarar un residuo",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 2,
            ),
          ),

          const SizedBox(height: 20),

          // Tarjetas de Métricas en Fila
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: "Residuos este mes",
                  value: "12",
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  title: "Pendientes de recojo",
                  value: "3",
                  color: AppColors.warningAmber,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Declaraciones Recientes
          Text(
            "Declaraciones recientes",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          _buildDeclarationCard(
            context,
            code: "11082026-TOXI-001",
            date: "11 ago",
            title: "Solución residual de sulfato de hierro(II) con trazas de cobre(II)",
            category: "Metales pesados",
            weight: "2.4 kg",
            categoryColor: AppColors.warningAmber,
            categoryBg: AppColors.warningAmberLight,
            onTap: () => onNavigate(2), // Ir a Resultado
          ),

          const SizedBox(height: 12),

          _buildDeclarationCard(
            context,
            code: "10082026-CORR-003",
            date: "10 ago",
            title: "Solución residual de ácido sulfúrico al 5 %",
            category: "Ácidos corrosivos",
            weight: "1.8 kg",
            categoryColor: AppColors.hazardRed,
            categoryBg: AppColors.hazardRedLight,
            onTap: () => onNavigate(2),
          ),

          const SizedBox(height: 24),

          // Accesos Secundarios
          Row(
            children: [
              Expanded(
                child: _buildQuickLinkCard(
                  context,
                  icon: Icons.shield_outlined,
                  iconColor: AppColors.primaryNavy,
                  title: "Revisar punto de acopio",
                  onTap: () => onNavigate(4), // Ir a Acopio
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickLinkCard(
                  context,
                  icon: Icons.menu_book_outlined,
                  iconColor: AppColors.primaryOrange,
                  title: "Guía rápida de residuos",
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Abriendo Guía Rápida de Manejo RESPEL ULima..."),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeclarationCard(
    BuildContext context, {
    required String code,
    required String date,
    required String title,
    required String category,
    required String weight,
    required Color categoryColor,
    required Color categoryBg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: categoryBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "● $category",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: categoryColor,
                    ),
                  ),
                ),
                Text(
                  weight,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLinkCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 90,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: iconColor, size: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
