import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/piezas.dart';
import '../../configs/tema.dart';
import '../../models/catalogos.dart';
import '../../models/residuo.dart';
import 'propuesta_controller.dart';

/// Propuesta de clasificación: lo que dedujo el sistema, para que una persona
/// lo confirme o lo corrija.
class PropuestaPage extends GetView<PropuestaController> {
  const PropuestaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Encabezado(
        titulo: 'Propuesta de clasificación',
        marca: controller.residuo?.idRegistro == null
            ? null
            : 'Visita ${controller.residuo!.idRegistro}',
        alVolver: controller.volverALaVisita,
      ),
      bottomNavigationBar: const _AccionesPropuesta(),
      body: Obx(() {
        final residuo = controller.residuo;
        if (residuo == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: SinContenido(
                icono: Icons.science_outlined,
                mensaje: 'No hay ningún residuo seleccionado.',
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (controller.error.value != null) ...[
              Aviso(
                titulo: 'No se pudo revisar',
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
            _Encabezado(residuo: residuo),
            const SizedBox(height: 16),
            _Confianza(residuo: residuo),
            if (residuo.observaciones.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Observaciones(residuo: residuo),
            ],
            const SizedBox(height: 16),
            const _NoMezclarCon(),
            const SizedBox(height: 16),
            _FichaTecnica(residuo: residuo),
            if (residuo.envaseRecomendado != null) ...[
              const SizedBox(height: 16),
              _EnvaseRecomendado(residuo: residuo),
            ],
            if (residuo.escalarCsbqr) ...[
              const SizedBox(height: 16),
              const _AvisoEscalamiento(),
            ],
          ],
        );
      }),
    );
  }
}

class _Encabezado extends GetView<PropuestaController> {
  const _Encabezado({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    return Panel(
      destacado: true,
      conFranja: true,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EtiquetaCampo(
            residuo.pendienteDeRevision
                ? 'Propuesta automática del sistema'
                : residuo.clasificacionCorregida
                    ? 'Clasificación corregida por una persona'
                    : 'Clasificación confirmada',
          ),
          const SizedBox(height: 8),
          Text(residuo.descripcion, style: AppTipografia.titulo(tam: 19)),
          const SizedBox(height: 6),
          Text(
            'Código ${residuo.codigoFormato ?? residuo.idResiduo}',
            style: AppTipografia.dato(tam: 11, color: AppColores.naranja),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DatoEtiquetado(
                  etiqueta: 'Categoría ULima',
                  valor: residuo.categoriaNombre,
                  colorValor: AppColores.info,
                ),
              ),
              Expanded(
                child: DatoEtiquetado(
                  etiqueta: 'Grupo de compatibilidad',
                  valor: residuo.grupoCompatibilidad,
                  colorValor: AppColores.peligro,
                ),
              ),
            ],
          ),
          if (residuo.clasificacionCorregida) ...[
            const SizedBox(height: 14),
            Pildora(
              'El sistema propuso: ${residuo.categoriaPropuestaNombre ?? "—"}',
              icono: Icons.history,
              color: AppColores.textoTenue,
              fondo: AppColores.fondo,
            ),
          ],
        ],
      ),
    );
  }
}

class _Confianza extends StatelessWidget {
  const _Confianza({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    return Panel(
      color: AppColores.superficieAlta,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: EtiquetaCampo('Nivel de confianza')),
              DistintivoConfianza(residuo.confianza),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            residuo.narrativa ?? 'Sin explicación registrada.',
            style: AppTipografia.dato(tam: 12, color: AppColores.textoTenue),
          ),
          if (!residuo.pendienteDeRevision && residuo.confirmadaPor != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.verified_outlined, size: 14, color: AppColores.seguro),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Revisada por ${residuo.confirmadaPor}',
                    style: AppTipografia.dato(tam: 11, color: AppColores.seguro),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Instrucciones de manejo que emite el clasificador.
///
/// No son adorno: incluyen avisos del tipo "categoría deducida de los insumos,
/// verifique antes de rotular", que es justo lo que esta pantalla pide hacer.
class _Observaciones extends StatelessWidget {
  const _Observaciones({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    return Aviso(
      titulo: 'Instrucciones de manejo',
      icono: Icons.assignment_outlined,
      color: AppColores.naranja,
      cuerpo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: residuo.observaciones
            .map(
              (texto) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.circle, size: 5, color: AppColores.naranja),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(texto, style: AppTipografia.dato(tam: 12)),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NoMezclarCon extends GetView<PropuestaController> {
  const _NoMezclarCon();

  @override
  Widget build(BuildContext context) {
    // `Obx` propio: el widget es `const` y las incompatibilidades dependen del
    // residuo seleccionado, que cambia al corregir la categoría.
    return Obx(() {
      final incompatibilidades = controller.incompatibilidades;
      if (incompatibilidades.isEmpty) return const SizedBox.shrink();

      return Aviso(
        titulo: 'No mezclar con',
        icono: Icons.block,
        color: AppColores.peligro,
        fondo: AppColores.peligroFondo,
        cuerpo: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: incompatibilidades
              .map(
                (texto) => Pildora(
                  texto,
                  color: const Color(0xFFFFDAD6),
                  fondo: AppColores.peligroIntenso,
                  borde: AppColores.peligro.withValues(alpha: 0.4),
                ),
              )
              .toList(),
        ),
      );
    });
  }
}

class _FichaTecnica extends StatelessWidget {
  const _FichaTecnica({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    final pesaje = residuo.pesoBrutoG == null
        ? '${residuo.cantidad.toStringAsFixed(3)} ${residuo.unidad}'
        : '${residuo.cantidad.toStringAsFixed(3)} ${residuo.unidad}  '
            '(${residuo.pesoBrutoG!.toStringAsFixed(0)} g bruto − '
            '${(residuo.taraG ?? 0).toStringAsFixed(0)} g tara)';

    return Panel(
      relleno: const EdgeInsets.symmetric(horizontal: 14),
      hijo: Column(
        children: [
          if (residuo.insumos.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EtiquetaCampo('Insumos declarados'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: residuo.insumos
                        .map((i) => Pildora(i, color: AppColores.naranja,
                            fondo: AppColores.fondo))
                        .toList(),
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
          ],
          DatoEtiquetado(
            etiqueta: 'Actividad y origen',
            valor: '${residuo.actividad ?? "—"} · ${residuo.origen ?? "—"}',
            enLinea: true,
          ),
          const Divider(height: 1),
          DatoEtiquetado(
            etiqueta: 'Característica peligrosa',
            valor: residuo.claseSunat ?? '—',
            enLinea: true,
          ),
          const Divider(height: 1),
          DatoEtiquetado(
            etiqueta: 'Código Basilea',
            valor: residuo.claseBasilea ?? '—',
            colorValor: AppColores.naranja,
            enLinea: true,
          ),
          const Divider(height: 1),
          DatoEtiquetado(etiqueta: 'Cantidad', valor: pesaje, enLinea: true),
          const Divider(height: 1),
          DatoEtiquetado(
            etiqueta: 'Estado físico y pH',
            valor: '${residuo.estadoFisico ?? "—"}'
                '${residuo.ph == null ? "" : " · pH ${residuo.ph!.toStringAsFixed(1)}"}',
            enLinea: true,
          ),
          const Divider(height: 1),
          DatoEtiquetado(
            etiqueta: 'Envase y dimensiones',
            valor: '${residuo.tipoEnvase ?? "—"}\n${residuo.dimensiones}',
            enLinea: true,
          ),
          const Divider(height: 1),
          DatoEtiquetado(
            etiqueta: 'Responsable de la generación',
            valor: residuo.responsable ?? '—',
            colorValor: AppColores.peligro,
            enLinea: true,
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _EnvaseRecomendado extends StatelessWidget {
  const _EnvaseRecomendado({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: AppColores.superficieAlta,
        border: Border(left: BorderSide(color: AppColores.naranja, width: 4)),
        borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EtiquetaCampo('Envase recomendado'),
          const SizedBox(height: 8),
          Text(residuo.envaseRecomendado!, style: AppTipografia.dato(tam: 12)),
        ],
      ),
    );
  }
}

class _AvisoEscalamiento extends StatelessWidget {
  const _AvisoEscalamiento();

  @override
  Widget build(BuildContext context) {
    return Aviso(
      titulo: 'Escalado al CSBQR',
      icono: Icons.priority_high,
      color: AppColores.peligro,
      fondo: AppColores.peligroFondo,
      cuerpo: Text(
        'Este residuo queda en evaluación y no puede juntarse con ningún otro '
        'hasta que el comité lo caracterice. Si usted sabe qué es, corrija la '
        'categoría y dejará de estar escalado.',
        style: AppTipografia.dato(tam: 12, color: AppColores.peligro),
      ),
    );
  }
}

/// Aceptar, corregir y seguir declarando.
class _AccionesPropuesta extends GetView<PropuestaController> {
  const _AccionesPropuesta();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final residuo = controller.residuo;
      if (residuo == null) return const SizedBox.shrink();

      return Container(
        decoration: const BoxDecoration(
          color: AppColores.superficie,
          border: Border(top: BorderSide(color: AppColores.borde)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dos botones por fila como máximo: con tres, las etiquetas en
                // versalitas espaciadas se partían a media palabra
                // ("RECLASIF / ICAR"). Lo secundario baja a un enlace de texto.
                if (residuo.pendienteDeRevision)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.revisando.value
                              ? null
                              : () => _elegirCategoria(context),
                          child: const Text('CORREGIR'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: controller.revisando.value ? null : controller.aceptar,
                          child: controller.revisando.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColores.sobreNaranja,
                                  ),
                                )
                              : const Text('CONFIRMAR CATEGORÍA'),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: controller.verKardex,
                          child: const Text('KARDEX'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: controller.verEtiqueta,
                          child: const Text('ROTULAR'),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: controller.declararOtro,
                        child: Text(
                          'DECLARAR OTRO',
                          style: AppTipografia.etiqueta(tam: 10, color: AppColores.naranja),
                        ),
                      ),
                    ),
                    // Una vez confirmada, reclasificar es excepcional: no
                    // merece el mismo peso visual que rotular.
                    if (!residuo.pendienteDeRevision)
                      Expanded(
                        child: TextButton(
                          onPressed: () => _elegirCategoria(context),
                          child: Text(
                            'RECLASIFICAR',
                            style: AppTipografia.etiqueta(
                              tam: 10,
                              color: AppColores.textoTenue,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// Hoja de selección con las 15 categorías de la ontología.
  Future<void> _elegirCategoria(BuildContext context) async {
    final elegida = await showModalBottomSheet<CategoriaUlima>(
      context: context,
      backgroundColor: AppColores.superficie,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (contexto) => _HojaCategorias(
        vigente: controller.residuo?.categoriaId,
        categorias: controller.categorias,
      ),
    );

    if (elegida != null) await controller.corregir(elegida);
  }
}

class _HojaCategorias extends StatelessWidget {
  const _HojaCategorias({required this.vigente, required this.categorias});

  final String? vigente;
  final List<CategoriaUlima> categorias;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (contexto, control) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColores.control,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ontología ULima', style: AppTipografia.titulo(tam: 17)),
                const SizedBox(height: 4),
                Text(
                  'Elija la categoría correcta. La propuesta del sistema se '
                  'conserva para poder medir cuánto acierta.',
                  style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: control,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: categorias.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (contexto, indice) {
                final categoria = categorias[indice];
                final esVigente = categoria.id == vigente;
                return InkWell(
                  onTap: esVigente ? null : () => Navigator.pop(contexto, categoria),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: esVigente ? AppColores.control : AppColores.fondo,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: esVigente ? AppColores.naranja : AppColores.borde,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                categoria.nombre,
                                style: AppTipografia.dato(tam: 13, peso: FontWeight.w700),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Grupo ${categoria.grupoCompatibilidad} · '
                                'Basilea ${categoria.claseBasilea}',
                                style: AppTipografia.dato(
                                  tam: 10,
                                  color: AppColores.textoTenue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (esVigente)
                          const Icon(Icons.check_circle, color: AppColores.naranja, size: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
