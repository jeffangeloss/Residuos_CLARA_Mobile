import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/navegacion.dart';
import '../../components/piezas.dart';
import '../../configs/tema.dart';
import '../../models/kardex.dart';
import '../../routes.dart';
import 'kardex_controller.dart';

/// Traza de custodia del residuo, del primer movimiento al último.
class KardexPage extends GetView<KardexController> {
  const KardexPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Encabezado(
        titulo: 'Kardex del residuo',
        marca: controller.residuo?.codigoFormato,
        alVolver: volverAtras,
      ),
      bottomNavigationBar: const NavegacionInferior(rutaActual: Rutas.kardex),
      body: Obx(() {
        final residuo = controller.residuo;
        if (residuo == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: SinContenido(
                icono: Icons.analytics_outlined,
                mensaje: 'Elija un residuo para ver su traza de custodia.',
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColores.naranja,
          backgroundColor: AppColores.superficie,
          onRefresh: controller.cargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              if (controller.error.value != null) ...[
                Aviso(
                  titulo: 'No se pudo completar',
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
              Panel(
                destacado: true,
                hijo: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(residuo.descripcion, style: AppTipografia.titulo(tam: 17)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DatoEtiquetado(
                            etiqueta: 'Estado actual',
                            valor: residuo.estado.replaceAll('_', ' '),
                            colorValor: AppColores.naranja,
                          ),
                        ),
                        Expanded(
                          child: DatoEtiquetado(
                            etiqueta: 'Ubicación',
                            valor: residuo.laboratorio ?? '—',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _AvanzarEstado(),
              const SizedBox(height: 20),
              const EtiquetaCampo('Movimientos registrados'),
              const SizedBox(height: 14),
              if (controller.cargando.value && controller.movimientos.isEmpty)
                const Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ))
              else
                for (var i = 0; i < controller.movimientos.length; i++)
                  _Movimiento(
                    movimiento: controller.movimientos[i],
                    esUltimo: i == controller.movimientos.length - 1,
                  ),
            ],
          ),
        );
      }),
    );
  }
}

class _AvanzarEstado extends GetView<KardexController> {
  const _AvanzarEstado();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final destinos = controller.destinosPosibles;

      if (destinos.isEmpty) {
        return Aviso(
          titulo: 'Ciclo cerrado',
          icono: Icons.lock_outline,
          color: AppColores.textoTenue,
          cuerpo: Text(
            'El residuo fue entregado al operador. Es un estado terminal: ya no '
            'se mueve dentro del campus.',
            style: AppTipografia.dato(tam: 12, color: AppColores.textoTenue),
          ),
        );
      }

      return Panel(
        color: AppColores.superficieAlta,
        hijo: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EtiquetaCampo('Avanzar el ciclo de vida'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: destinos.map((destino) {
                final esTerminal = destino == 'DISPUESTO';
                return OutlinedButton(
                  onPressed: controller.moviendo.value
                      ? null
                      : () => esTerminal
                          ? _confirmarDisposicion(context)
                          : controller.avanzarA(destino),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    foregroundColor: esTerminal ? AppColores.peligro : AppColores.textoTenue,
                    side: BorderSide(
                      color: esTerminal ? AppColores.peligro : AppColores.infoFondo,
                    ),
                  ),
                  child: Text(destino.replaceAll('_', ' ')),
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

  /// Disponer es irreversible: el residuo sale con el operador y su estado no
  /// admite vuelta atrás. Por eso se confirma aparte.
  Future<void> _confirmarDisposicion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        backgroundColor: AppColores.superficie,
        title: Text('¿Marcar como dispuesto?', style: AppTipografia.titulo(tam: 17)),
        content: Text(
          'Significa que el residuo se entregó al operador. Es un estado '
          'terminal y no se puede deshacer.',
          style: AppTipografia.cuerpo(tam: 13, color: AppColores.textoTenue),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text('Cancelar', style: AppTipografia.dato(color: AppColores.textoTenue)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text('Confirmar', style: AppTipografia.dato(color: AppColores.peligro)),
          ),
        ],
      ),
    );
    if (confirmado == true) await controller.avanzarA('DISPUESTO');
  }
}

class _Movimiento extends StatelessWidget {
  const _Movimiento({required this.movimiento, required this.esUltimo});

  final MovimientoKardex movimiento;
  final bool esUltimo;

  @override
  Widget build(BuildContext context) {
    final color = switch (movimiento.tipoMovimiento) {
      'ENTRADA' => AppColores.seguro,
      'SALIDA' => AppColores.peligro,
      'TRANSFERENCIA' => AppColores.info,
      _ => AppColores.naranja,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 11,
                height: 11,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!esUltimo)
                Expanded(child: Container(width: 1.5, color: AppColores.borde)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: esUltimo ? 0 : 16),
              child: Panel(
                relleno: const EdgeInsets.all(13),
                hijo: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            KardexController.tituloDe(movimiento),
                            style: AppTipografia.dato(tam: 12, peso: FontWeight.w700),
                          ),
                        ),
                        Pildora(movimiento.tipoMovimiento, color: color,
                            fondo: AppColores.fondo),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movimiento.registradoEn.replaceFirst('T', ' ').split('.').first,
                      style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Registró: ${movimiento.registradoPor}'
                      '${movimiento.cantidadG == null ? "" : " · ${movimiento.cantidadG!.toStringAsFixed(0)} g"}',
                      style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
                    ),
                    if (movimiento.observacion != null) ...[
                      const SizedBox(height: 8),
                      Text(movimiento.observacion!, style: AppTipografia.dato(tam: 11)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
