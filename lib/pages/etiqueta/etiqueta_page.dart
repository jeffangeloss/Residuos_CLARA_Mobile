import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../components/navegacion.dart';
import '../../components/piezas.dart';
import '../../configs/tema.dart';
import '../../models/residuo.dart';
import '../../routes.dart';
import '../../services/sesion_service.dart';

/// Vista previa de la etiqueta que se imprime y se pega en el envase.
///
/// La etiqueta definitiva la genera el backend en PDF de 10×15 cm, que es lo
/// que se manda a imprimir. Esto es la comprobación de que lo impreso dirá lo
/// que tiene que decir, sin bajar el archivo para verlo.
class EtiquetaPage extends StatelessWidget {
  const EtiquetaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sesion = SesionService.to;

    return Scaffold(
      appBar: const Encabezado(
        titulo: 'Etiqueta del residuo',
        marca: 'Formato 10 × 15 cm',
        alVolver: volverAtras,
      ),
      bottomNavigationBar: const NavegacionInferior(rutaActual: Rutas.etiqueta),
      body: Obx(() {
        final residuo = sesion.seleccionado.value;
        if (residuo == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: SinContenido(
                icono: Icons.print_outlined,
                mensaje: 'Elija un residuo para ver su etiqueta.',
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (residuo.pendienteDeRevision) ...[
              Aviso(
                titulo: 'Clasificación sin revisar',
                icono: Icons.pending_outlined,
                color: AppColores.naranja,
                cuerpo: Text(
                  'Nadie ha confirmado todavía la categoría propuesta. Conviene '
                  'revisarla antes de rotular el envase.',
                  style: AppTipografia.dato(tam: 12, color: AppColores.textoTenue),
                ),
              ),
              const SizedBox(height: 16),
            ],
            _Etiqueta(residuo: residuo),
            const SizedBox(height: 20),
            _EnlaceImpresion(residuo: residuo, sesion: sesion),
          ],
        );
      }),
    );
  }
}

/// La etiqueta en sí, sobre fondo claro porque se imprime en papel.
class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    const tinta = Color(0xFF1A1A1A);
    const tintaTenue = Color(0xFF5A5A5A);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black26, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banda de peligro roja, como la del formato impreso.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            color: const Color(0xFFC0392B),
            child: Text(
              'RESIDUO PELIGROSO',
              textAlign: TextAlign.center,
              style: AppTipografia.etiqueta(tam: 15, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  residuo.descripcion,
                  style: AppTipografia.titulo(tam: 18, color: tinta),
                ),
                const SizedBox(height: 4),
                Text(
                  residuo.categoriaNombre,
                  style: AppTipografia.dato(tam: 12, color: tintaTenue),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.black26, height: 1),
                ),
                _FilaEtiqueta(
                  etiqueta: 'Código',
                  valor: residuo.codigoFormato ?? residuo.idResiduo,
                ),
                _FilaEtiqueta(etiqueta: 'Registro', valor: residuo.idRegistro ?? '—'),
                _FilaEtiqueta(
                  etiqueta: 'Característica',
                  valor: residuo.claseSunat ?? '—',
                ),
                _FilaEtiqueta(etiqueta: 'Basilea', valor: residuo.claseBasilea ?? '—'),
                _FilaEtiqueta(
                  etiqueta: 'Cantidad',
                  valor: '${residuo.cantidad.toStringAsFixed(3)} ${residuo.unidad}',
                ),
                _FilaEtiqueta(
                  etiqueta: 'Estado y pH',
                  valor: '${residuo.estadoFisico ?? "—"}'
                      '${residuo.ph == null ? "" : " · pH ${residuo.ph!.toStringAsFixed(1)}"}',
                ),
                _FilaEtiqueta(etiqueta: 'Laboratorio', valor: residuo.laboratorio ?? '—'),
                _FilaEtiqueta(etiqueta: 'Responsable', valor: residuo.responsable ?? '—'),
                _FilaEtiqueta(etiqueta: 'Fecha', valor: residuo.fecha),
                const SizedBox(height: 14),
                // Las incompatibilidades reales, no una remisión a la matriz.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFADBD8),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFC0392B)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NO MEZCLAR CON',
                        style: AppTipografia.etiqueta(
                          tam: 10,
                          color: const Color(0xFF922B21),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        residuo.noMezclarCon?.isNotEmpty == true
                            ? residuo.noMezclarCon!
                            : 'Sin incompatibilidades registradas',
                        style: AppTipografia.dato(tam: 11, color: tinta),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: tinta, width: 1.5),
                      ),
                      child: const Icon(Icons.qr_code_2, size: 40, color: tinta),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'El código QR lleva el identificador técnico',
                            style: AppTipografia.dato(tam: 9, color: tintaTenue),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            residuo.idResiduo,
                            style: AppTipografia.dato(
                              tam: 11,
                              peso: FontWeight.w800,
                              color: tinta,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaEtiqueta extends StatelessWidget {
  const _FilaEtiqueta({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              etiqueta.toUpperCase(),
              style: AppTipografia.etiqueta(tam: 9, color: const Color(0xFF5A5A5A)),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: AppTipografia.dato(
                tam: 11,
                peso: FontWeight.w700,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnlaceImpresion extends StatelessWidget {
  const _EnlaceImpresion({required this.residuo, required this.sesion});

  final Residuo residuo;
  final SesionService sesion;

  @override
  Widget build(BuildContext context) {
    final url = sesion.servicio.urlEtiqueta(residuo.idResiduo);

    return Panel(
      color: AppColores.superficieAlta,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EtiquetaCampo('Etiqueta imprimible'),
          const SizedBox(height: 8),
          Text(
            'El PDF de 10 × 15 cm lo genera el servidor. Abra esta dirección '
            'desde un equipo con impresora.',
            style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
          ),
          const SizedBox(height: 12),
          SelectableText(url, style: AppTipografia.dato(tam: 11, color: AppColores.naranja)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: url));
              Get.snackbar(
                'Dirección copiada',
                'Péguela en el navegador del equipo con impresora.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('COPIAR DIRECCIÓN'),
          ),
        ],
      ),
    );
  }
}
