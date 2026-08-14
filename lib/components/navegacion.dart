import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../configs/tema.dart';
import '../routes.dart';
import '../services/sesion_service.dart';

/// Barra inferior con los seis destinos de la maqueta.
///
/// Kardex y Etiqueta necesitan un residuo elegido; si no lo hay, se avisa en
/// lugar de abrir una pantalla vacía que no explica por qué está vacía.
class NavegacionInferior extends StatelessWidget {
  const NavegacionInferior({super.key, required this.rutaActual});

  final String rutaActual;

  static const _destinos = <_Destino>[
    _Destino(Rutas.visita, 'Visita', Icons.assignment_outlined, Icons.assignment),
    _Destino(Rutas.inventario, 'Inventario', Icons.inventory_2_outlined, Icons.inventory_2),
    _Destino(Rutas.asistente, 'Declarar', Icons.add_chart_outlined, Icons.add_chart),
    _Destino(Rutas.acopio, 'Acopio', Icons.warning_amber_outlined, Icons.warning),
    _Destino(Rutas.kardex, 'Kardex', Icons.analytics_outlined, Icons.analytics),
    _Destino(Rutas.etiqueta, 'Etiqueta', Icons.print_outlined, Icons.print),
  ];

  static const _exigenResiduo = {Rutas.kardex, Rutas.etiqueta};

  void _ir(String destino) {
    if (destino == rutaActual) return;

    if (_exigenResiduo.contains(destino) && SesionService.to.seleccionado.value == null) {
      Get.snackbar(
        'Ningún residuo elegido',
        'Abra un residuo de la visita para ver su kardex o su etiqueta.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (destino == Rutas.asistente && !SesionService.to.hayVisitaAbierta) {
      Get.snackbar(
        'No hay visita abierta',
        'Abra el registro de la visita antes de declarar residuos.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.offAllNamed(destino);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColores.superficie,
        border: Border(top: BorderSide(color: AppColores.borde)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _destinos.map((destino) {
              final activo = destino.ruta == rutaActual;
              return Expanded(
                child: InkWell(
                  onTap: () => _ir(destino.ruta),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          activo ? destino.iconoActivo : destino.icono,
                          size: 22,
                          color: activo ? AppColores.naranja : AppColores.textoTenue,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          destino.texto.toUpperCase(),
                          style: AppTipografia.etiqueta(
                            tam: 8,
                            color: activo ? AppColores.naranja : AppColores.textoTenue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _Destino {
  const _Destino(this.ruta, this.texto, this.icono, this.iconoActivo);

  final String ruta;
  final String texto;
  final IconData icono;
  final IconData iconoActivo;
}
