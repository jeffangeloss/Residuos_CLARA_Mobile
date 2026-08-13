import 'package:flutter/material.dart';
import 'models/waste_models.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/wizard_screen.dart';
import 'screens/result_screen.dart';
import 'screens/label_screen.dart';
import 'screens/acopio_screen.dart';
import 'screens/declaration_screen.dart';
import 'screens/csbqr_panel_screen.dart';

void main() {
  runApp(const ResiduosClaraMobileApp());
}

class ResiduosClaraMobileApp extends StatelessWidget {
  const ResiduosClaraMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CLARA+ Residuos Peligrosos ULima',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationContainer(),
    );
  }
}

class MainNavigationContainer extends StatefulWidget {
  const MainNavigationContainer({super.key});

  @override
  State<MainNavigationContainer> createState() => _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer> {
  int _currentScreenIndex = 0; // 0..6 (Las 7 pantallas de la especificación)
  ResultadoClasificacion? _latestResult;

  void _navigateToScreen(int index) {
    setState(() {
      _currentScreenIndex = index;
    });
  }

  void _onClassificationComplete(ResultadoClasificacion result) {
    setState(() {
      _latestResult = result;
      _currentScreenIndex = 2; // Ir a Resultado (Pantalla 3)
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(onNavigate: _navigateToScreen),
      WizardScreen(onClassificationDone: _onClassificationComplete),
      ResultScreen(
        result: _latestResult ??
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
              narrativa: "Es una solución de sulfato de hierro con trazas de cobre del decantado. Catalogada como peligrosa.",
            ),
        onGoToLabel: () => _navigateToScreen(3),
        onGoToDeclaration: () => _navigateToScreen(5),
      ),
      LabelScreen(result: _latestResult),
      const AcopioScreen(),
      const DeclarationScreen(),
      const CsbqrPanelScreen(),
    ];

    final List<String> screenTitles = [
      "1. Inicio — Mis Declaraciones",
      "2. Asistente de Captura (4 Pasos)",
      "3. Resultado de Clasificación",
      "4. Etiqueta Oficial (10×15 cm)",
      "5. Verificador de Acopio",
      "6. Declaración del Período",
      "7. Panel de Control CSBQR",
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text("✴", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            const Text(
              "CLARA",
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5, color: Colors.white),
            ),
            const Text("+", style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w900, fontSize: 20)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.softOrangeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "Lic. Álvarez",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryOrange),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Bar de Selección Rápida de Pantallas (1..7)
          Container(
            height: 48,
            color: AppColors.primaryNavy,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              itemCount: screenTitles.length,
              itemBuilder: (context, index) {
                final isSelected = _currentScreenIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(
                      "${index + 1}. ${_shortTitle(index)}",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.primaryNavy,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primaryOrange,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected ? AppColors.primaryOrange : Colors.white24,
                    ),
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (selected) _navigateToScreen(index);
                    },
                  ),
                );
              },
            ),
          ),

          // Pantalla Activa
          Expanded(child: screens[_currentScreenIndex]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _mapScreenToBottomNav(_currentScreenIndex),
        onTap: (index) {
          if (index == 0) _navigateToScreen(0); // Inicio
          if (index == 1) _navigateToScreen(1); // Capturar
          if (index == 2) _navigateToScreen(4); // Acopio
          if (index == 3) _navigateToScreen(5); // Declaración
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryOrange,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: "Declarar"),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: "Acopio"),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: "Reportes"),
        ],
      ),
    );
  }

  String _shortTitle(int index) {
    switch (index) {
      case 0:
        return "Inicio";
      case 1:
        return "Captura";
      case 2:
        return "Resultado";
      case 3:
        return "Etiqueta";
      case 4:
        return "Acopio";
      case 5:
        return "Declaración";
      case 6:
        return "CSBQR";
      default:
        return "";
    }
  }

  int _mapScreenToBottomNav(int screenIndex) {
    if (screenIndex == 0) return 0;
    if (screenIndex == 1 || screenIndex == 2 || screenIndex == 3) return 1;
    if (screenIndex == 4) return 2;
    return 3;
  }
}
