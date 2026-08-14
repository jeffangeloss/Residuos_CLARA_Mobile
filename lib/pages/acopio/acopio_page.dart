import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/navegacion.dart';
import '../../components/piezas.dart';
import '../../configs/tema.dart';
import '../../models/kardex.dart';
import '../../models/residuo.dart';
import '../../routes.dart';
import 'acopio_controller.dart';

/// Verificador de compatibilidad en el punto de acopio.
class AcopioPage extends GetView<AcopioController> {
  const AcopioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Encabezado(titulo: 'Verificador de acopio', marca: 'Matriz CSBQR 11×11'),
      bottomNavigationBar: const NavegacionInferior(rutaActual: Rutas.acopio),
      body: Obx(() {
        if (controller.cargando.value && controller.disponibles.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppColores.naranja,
                backgroundColor: AppColores.superficie,
                onRefresh: controller.cargar,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (controller.error.value != null) ...[
                      Aviso(
                        titulo: 'No se pudo verificar',
                        icono: Icons.error_outline,
                        color: AppColores.peligro,
                        fondo: AppColores.peligroFondo,
                        cuerpo: Text(
                          controller.error.value!,
                          style: AppTipografia.dato(tam: 12, color: AppColores.peligro),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (controller.veredicto.value != null) ...[
                      _Veredicto(resultado: controller.veredicto.value!),
                      const SizedBox(height: 18),
                    ],
                    const EtiquetaCampo('Elija los residuos que irían juntos'),
                    const SizedBox(height: 12),
                    if (controller.disponibles.isEmpty)
                      const SinContenido(
                        icono: Icons.warning_amber_outlined,
                        mensaje: 'No hay residuos disponibles para acopiar.',
                      )
                    else
                      for (final residuo in controller.disponibles) ...[
                        _FilaSeleccion(residuo: residuo),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
              ),
            ),
            const _BarraVerificacion(),
          ],
        );
      }),
    );
  }
}

class _FilaSeleccion extends GetView<AcopioController> {
  const _FilaSeleccion({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final elegido = controller.elegidos.contains(residuo.idResiduo);
      return GestureDetector(
        onTap: () => controller.alternar(residuo),
        child: Panel(
          relleno: const EdgeInsets.all(12),
          colorBorde: elegido ? AppColores.naranja : null,
          color: elegido ? AppColores.control : null,
          hijo: Row(
            children: [
              Icon(
                elegido ? Icons.check_box : Icons.check_box_outline_blank,
                color: elegido ? AppColores.naranja : AppColores.textoTenue,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      residuo.descripcion,
                      style: AppTipografia.dato(tam: 12, peso: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${residuo.codigoFormato ?? residuo.idResiduo} · '
                      '${residuo.laboratorio ?? "—"}',
                      style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Pildora(
                residuo.grupoCompatibilidad,
                color: AppColores.peligro,
                fondo: AppColores.peligroFondo,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Veredicto extends StatelessWidget {
  const _Veredicto({required this.resultado});

  final Compatibilidad resultado;

  @override
  Widget build(BuildContext context) {
    final color = AppColores.deVeredicto(resultado.veredicto);
    final titulo = switch (resultado.veredicto) {
      'NUNCA' => 'No juntar. Incompatibilidad grave',
      'SEGREGAR' => 'Segregar en bandejas distintas',
      _ => 'Compatibles en el mismo punto',
    };

    return Panel(
      destacado: true,
      colorBorde: color,
      conFranja: resultado.esProhibido,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                resultado.esProhibido
                    ? Icons.dangerous
                    : resultado.veredicto == 'SEGREGAR'
                        ? Icons.warning_amber
                        : Icons.check_circle,
                color: color,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(titulo, style: AppTipografia.titulo(tam: 16, color: color)),
              ),
            ],
          ),
          if (resultado.razon != null) ...[
            const SizedBox(height: 10),
            Text(
              resultado.razon!,
              style: AppTipografia.dato(tam: 12, color: AppColores.textoTenue),
            ),
          ],
          if (resultado.conflictos.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            const EtiquetaCampo('Pares en conflicto'),
            const SizedBox(height: 10),
            for (final conflicto in resultado.conflictos) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColores.fondo,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColores.deVeredicto(conflicto.veredicto)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${conflicto.grupoA} + ${conflicto.grupoB} → ${conflicto.veredicto}',
                      style: AppTipografia.dato(
                        tam: 11,
                        peso: FontWeight.w800,
                        color: AppColores.deVeredicto(conflicto.veredicto),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      conflicto.razon,
                      style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BarraVerificacion extends GetView<AcopioController> {
  const _BarraVerificacion();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        decoration: const BoxDecoration(
          color: AppColores.superficie,
          border: Border(top: BorderSide(color: AppColores.borde)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${controller.elegidos.length} elegidos',
                        style: AppTipografia.dato(tam: 13, peso: FontWeight.w700),
                      ),
                      if (controller.gruposElegidos.isNotEmpty)
                        Text(
                          controller.gruposElegidos.join(' · '),
                          style: AppTipografia.dato(
                            tam: 9,
                            color: AppColores.textoTenue,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (controller.elegidos.isNotEmpty)
                  TextButton(
                    onPressed: controller.limpiar,
                    child: Text(
                      'LIMPIAR',
                      style: AppTipografia.etiqueta(tam: 11, color: AppColores.textoTenue),
                    ),
                  ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    onPressed: controller.puedeVerificar ? controller.verificar : null,
                    child: controller.verificando.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColores.sobreNaranja,
                            ),
                          )
                        : const Text('VERIFICAR'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
