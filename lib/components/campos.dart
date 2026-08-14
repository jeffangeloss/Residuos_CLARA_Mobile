/// Controles de formulario de la captura.
///
/// Todos comparten la misma estructura —etiqueta en versalitas encima, control
/// debajo— para que el asistente se lea como el formato impreso que sustituye.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../configs/tema.dart';
import 'piezas.dart';

/// Campo de texto con su etiqueta.
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.controlador,
    this.pista,
    this.obligatorio = false,
    this.lineas = 1,
    this.teclado,
    this.formateadores,
    this.alCambiar,
  });

  final String etiqueta;
  final TextEditingController controlador;
  final String? pista;
  final bool obligatorio;
  final int lineas;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formateadores;
  final ValueChanged<String>? alCambiar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo(etiqueta, obligatorio: obligatorio),
        const SizedBox(height: 6),
        TextField(
          controller: controlador,
          maxLines: lineas,
          keyboardType: teclado,
          inputFormatters: formateadores,
          onChanged: alCambiar,
          style: AppTipografia.dato(tam: 13),
          decoration: InputDecoration(hintText: pista),
        ),
      ],
    );
  }
}

/// Campo numérico. Acepta coma o punto como separador decimal, porque el
/// teclado del teléfono ofrece uno u otro según el idioma del sistema y una
/// coma escrita a mano no debería invalidar un pesaje.
class CampoNumero extends StatelessWidget {
  const CampoNumero({
    super.key,
    required this.etiqueta,
    required this.controlador,
    this.sufijo,
    this.obligatorio = false,
    this.alCambiar,
  });

  final String etiqueta;
  final TextEditingController controlador;
  final String? sufijo;
  final bool obligatorio;
  final ValueChanged<String>? alCambiar;

  /// Lee el valor del campo, admitiendo coma decimal.
  static double? leer(TextEditingController controlador) =>
      double.tryParse(controlador.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo(etiqueta, obligatorio: obligatorio),
        const SizedBox(height: 6),
        TextField(
          controller: controlador,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          onChanged: alCambiar,
          style: AppTipografia.dato(tam: 14, peso: FontWeight.w700),
          decoration: InputDecoration(suffixText: sufijo, hintText: '0'),
        ),
      ],
    );
  }
}

/// Desplegable sobre un catálogo. Sustituye al texto libre.
class Selector<T> extends StatelessWidget {
  const Selector({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.textoDe,
    required this.alElegir,
    this.valor,
    this.pista = 'Seleccione…',
    this.obligatorio = false,
    this.notaDe,
  });

  final String etiqueta;
  final List<T> opciones;
  final T? valor;
  final String Function(T) textoDe;

  /// Segunda línea de una opción: sirve para avisar de lo que no es oficial.
  final String? Function(T)? notaDe;

  final ValueChanged<T?> alElegir;
  final String pista;
  final bool obligatorio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo(etiqueta, obligatorio: obligatorio),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: opciones.contains(valor) ? valor : null,
          isExpanded: true,
          dropdownColor: AppColores.superficie,
          style: AppTipografia.dato(tam: 13),
          hint: Text(
            pista,
            style: AppTipografia.dato(
              tam: 13,
              color: AppColores.textoTenue.withValues(alpha: 0.6),
            ),
          ),
          icon: const Icon(Icons.expand_more, color: AppColores.naranja),
          items: opciones.map((opcion) {
            final nota = notaDe?.call(opcion);
            return DropdownMenuItem<T>(
              value: opcion,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    textoDe(opcion),
                    style: AppTipografia.dato(tam: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (nota != null)
                    Text(nota, style: AppTipografia.dato(tam: 9, color: AppColores.textoTenue)),
                ],
              ),
            );
          }).toList(),
          onChanged: alElegir,
        ),
      ],
    );
  }
}

/// Elección entre pocas opciones, todas visibles. Para estado físico y origen.
class Conmutador extends StatelessWidget {
  const Conmutador({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.valor,
    required this.alElegir,
  });

  final String etiqueta;
  final List<String> opciones;
  final String valor;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo(etiqueta),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColores.fondo,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColores.borde),
          ),
          child: Row(
            children: opciones.map((opcion) {
              final activa = opcion == valor;
              return Expanded(
                child: GestureDetector(
                  onTap: () => alElegir(opcion),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: activa ? AppColores.naranja : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      opcion,
                      textAlign: TextAlign.center,
                      style: AppTipografia.etiqueta(
                        tam: 11,
                        color: activa ? AppColores.sobreNaranja : AppColores.textoTenue,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

/// Interruptor de un indicador explícito de peligrosidad.
///
/// Marcarlo fija la categoría directamente: quien tiene el envase delante sabe
/// que es punzocortante mejor que cualquier deducción a partir del nombre.
class InterruptorIndicador extends StatelessWidget {
  const InterruptorIndicador({
    super.key,
    required this.texto,
    required this.icono,
    required this.activo,
    required this.alPulsar,
  });

  final String texto;
  final IconData icono;
  final bool activo;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPulsar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: activo ? AppColores.naranja : AppColores.fondo,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: activo ? AppColores.naranja : AppColores.borde),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              size: 17,
              color: activo ? AppColores.sobreNaranja : AppColores.textoTenue,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                texto,
                style: AppTipografia.dato(
                  tam: 12,
                  peso: activo ? FontWeight.w700 : FontWeight.w400,
                  color: activo ? AppColores.sobreNaranja : AppColores.textoTenue,
                ),
              ),
            ),
            Icon(
              activo ? Icons.toggle_on : Icons.toggle_off,
              size: 22,
              color: activo ? AppColores.sobreNaranja : AppColores.textoTenue,
            ),
          ],
        ),
      ),
    );
  }
}

/// Escala de pH con su regleta de color.
class EscalaPh extends StatelessWidget {
  const EscalaPh({super.key, required this.valor, required this.alCambiar});

  final double valor;
  final ValueChanged<double> alCambiar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: EtiquetaCampo('Medición de pH')),
            Text(
              valor.toStringAsFixed(1),
              style: AppTipografia.dato(tam: 15, peso: FontWeight.w800, color: AppColores.naranja),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF0000), Color(0xFFFF7F00), Color(0xFFFFFF00),
                Color(0xFF00FF00), Color(0xFF0000FF), Color(0xFF4B0082),
                Color(0xFF9400D3),
              ],
            ),
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            activeTrackColor: AppColores.borde,
            inactiveTrackColor: AppColores.borde,
            thumbColor: Colors.white,
            overlayColor: AppColores.naranja.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: valor.clamp(0, 14),
            max: 14,
            divisions: 140,
            onChanged: alCambiar,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0 ácido', style: AppTipografia.dato(tam: 9, color: AppColores.textoTenue)),
            Text('7 neutro', style: AppTipografia.dato(tam: 9, color: AppColores.textoTenue)),
            Text('14 alcalino', style: AppTipografia.dato(tam: 9, color: AppColores.textoTenue)),
          ],
        ),
      ],
    );
  }
}
