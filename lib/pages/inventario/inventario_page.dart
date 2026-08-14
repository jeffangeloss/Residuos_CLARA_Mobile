import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/navegacion.dart';
import '../../components/piezas.dart';
import '../../components/tarjeta_residuo.dart';
import '../../configs/tema.dart';
import '../../routes.dart';
import 'inventario_controller.dart';

/// Historial de residuos declarados, con filtro por estado.
class InventarioPage extends GetView<InventarioController> {
  const InventarioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Encabezado(titulo: 'Inventario', marca: 'Residuos declarados'),
      bottomNavigationBar: const NavegacionInferior(rutaActual: Rutas.inventario),
      body: Obx(() {
        if (controller.cargando.value && controller.residuos.isEmpty) {
          return const Center(child: CircularProgressIndicator());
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
                  titulo: 'No se pudo consultar',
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
              const _Resumen(),
              const SizedBox(height: 16),
              const _Filtros(),
              const SizedBox(height: 18),
              if (controller.residuos.isEmpty)
                const SinContenido(
                  icono: Icons.inventory_2_outlined,
                  mensaje: 'No hay residuos que coincidan con el filtro.',
                )
              else
                for (final residuo in controller.residuos) ...[
                  TarjetaResiduo(
                    residuo: residuo,
                    mostrarLaboratorio: true,
                    alPulsar: () => controller.abrir(residuo),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      }),
    );
  }
}

class _Resumen extends GetView<InventarioController> {
  const _Resumen();

  @override
  Widget build(BuildContext context) {
    // `Obx` propio: el widget es `const` y las cifras cambian con cada filtro.
    return Obx(
      () => Panel(
        color: AppColores.superficieAlta,
        hijo: Row(
          children: [
            Expanded(
              child: DatoEtiquetado(
                etiqueta: 'Residuos listados',
                valor: '${controller.residuos.length}',
                colorValor: AppColores.naranja,
              ),
            ),
            Expanded(
              child: DatoEtiquetado(
                etiqueta: 'Sin revisar',
                valor: '${controller.sinRevisar}',
                colorValor: controller.sinRevisar > 0
                    ? AppColores.peligro
                    : AppColores.seguro,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Filtros extends GetView<InventarioController> {
  const _Filtros();

  @override
  Widget build(BuildContext context) {
    // `Obx` propio: el widget es `const` y la píldora activa depende del filtro.
    //
    // El valor se lee **aquí**, en el cuerpo del `Obx`, y no dentro del
    // `itemBuilder`: la lista construye sus elementos de forma perezosa, así
    // que el `itemBuilder` corre fuera del ámbito reactivo y GetX no vería
    // ninguna variable observable. Eso es lo que provocaba el aviso
    // "improper use of a GetX" sobre la propia pantalla.
    return SizedBox(
      height: 34,
      child: Obx(() {
        final seleccionado = controller.estado.value;

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: InventarioController.estados.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (contexto, indice) {
            final estado = InventarioController.estados[indice];
            final activo = estado == seleccionado;
            return GestureDetector(
              onTap: () => controller.filtrarPor(estado),
              child: Pildora(
                estado.replaceAll('_', ' '),
                color: activo ? AppColores.sobreNaranja : AppColores.textoTenue,
                fondo: activo ? AppColores.naranja : AppColores.superficie,
              ),
            );
          },
        );
      }),
    );
  }
}
