import 'package:flutter/material.dart';

import '../configs/tema.dart';
import '../models/residuo.dart';
import 'piezas.dart';

/// Tarjeta de un residuo declarado, tal como aparece en la lista de la visita
/// y en el inventario.
class TarjetaResiduo extends StatelessWidget {
  const TarjetaResiduo({
    super.key,
    required this.residuo,
    this.alPulsar,
    this.mostrarLaboratorio = false,
  });

  final Residuo residuo;
  final VoidCallback? alPulsar;

  /// En el inventario, donde se ven residuos de varias visitas, el laboratorio
  /// es lo que distingue una tarjeta de otra.
  final bool mostrarLaboratorio;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPulsar,
      child: Panel(
        conFranja: true,
        relleno: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        hijo: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Pildora(
                            residuo.codigoFormato ?? residuo.idResiduo,
                            color: AppColores.naranja,
                            fondo: AppColores.fondo,
                            borde: AppColores.naranja.withValues(alpha: 0.35),
                          ),
                          if (residuo.tipoEnvase != null)
                            Text(
                              residuo.tipoEnvase!,
                              style: AppTipografia.dato(
                                tam: 10,
                                color: AppColores.textoTenue,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        residuo.descripcion,
                        style: AppTipografia.cuerpo(tam: 15, peso: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Pildora(
                  residuo.categoriaNombre,
                  color: AppColores.info,
                  fondo: AppColores.infoFondo,
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DatoEtiquetado(
                    etiqueta: 'Cantidad',
                    valor: '${residuo.cantidad.toStringAsFixed(3)} ${residuo.unidad}',
                  ),
                ),
                Expanded(
                  child: DatoEtiquetado(
                    etiqueta: mostrarLaboratorio ? 'Laboratorio' : 'Resp. generación',
                    valor: (mostrarLaboratorio ? residuo.laboratorio : residuo.responsable) ?? '—',
                    colorValor: mostrarLaboratorio ? null : AppColores.peligro,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // `Wrap` y no `Row`: en un residuo sin revisar caben aquí el
            // estado, el distintivo de confianza y la llamada a la acción, y
            // en una pantalla estrecha se desbordaban. Así pasan a dos líneas
            // en vez de recortarse.
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _MarcaRevision(residuo: residuo),
                Text(
                  residuo.pendienteDeRevision ? 'Revisar propuesta →' : 'Ver ficha →',
                  style: AppTipografia.dato(
                    tam: 11,
                    peso: FontWeight.w700,
                    color: AppColores.naranja,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado de la revisión humana de la propuesta.
///
/// Tres situaciones distintas y visibles de un vistazo: sin revisar, aceptada
/// tal cual, o corregida por una persona. Es la información que el CSBQR
/// necesita para saber de qué se puede fiar.
class _MarcaRevision extends StatelessWidget {
  const _MarcaRevision({required this.residuo});

  final Residuo residuo;

  @override
  Widget build(BuildContext context) {
    if (residuo.pendienteDeRevision) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pending_outlined, size: 14, color: AppColores.textoTenue),
              const SizedBox(width: 5),
              Text(
                'Sin revisar',
                style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
              ),
            ],
          ),
          DistintivoConfianza(residuo.confianza),
        ],
      );
    }

    final corregida = residuo.clasificacionCorregida;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          corregida ? Icons.edit_note : Icons.verified_outlined,
          size: 15,
          color: corregida ? AppColores.naranja : AppColores.seguro,
        ),
        const SizedBox(width: 5),
        Text(
          corregida ? 'Corregida' : 'Confirmada',
          style: AppTipografia.dato(
            tam: 11,
            peso: FontWeight.w700,
            color: corregida ? AppColores.naranja : AppColores.seguro,
          ),
        ),
      ],
    );
  }
}
