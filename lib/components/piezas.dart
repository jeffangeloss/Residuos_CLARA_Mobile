/// Piezas visuales que se repiten en toda la app.
///
/// Salen de la maqueta `clara+---gestión-de-residuos`: la franja de peligro, la
/// tarjeta con borde naranja, la etiqueta de campo en versalitas y la píldora
/// de dato. Están aquí y no copiadas en cada pantalla porque un cambio de
/// paleta debe ser un cambio, no siete.
library;

import 'package:flutter/material.dart';

import '../configs/tema.dart';

/// Franja diagonal de peligro, como la cinta de señalización de un laboratorio.
class FranjaPeligro extends StatelessWidget {
  const FranjaPeligro({super.key, this.alto = 6});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      child: CustomPaint(painter: _PintorFranja(), size: Size.infinite),
    );
  }
}

class _PintorFranja extends CustomPainter {
  @override
  void paint(Canvas lienzo, Size medida) {
    final pincel = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 8;

    // Diagonales a 45°, repetidas cada 20 px.
    for (double x = -medida.height; x < medida.width + medida.height; x += 20) {
      lienzo.drawLine(
        Offset(x, medida.height),
        Offset(x + medida.height, 0),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tarjeta base de la app.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.hijo,
    this.destacado = false,
    this.conFranja = false,
    this.relleno = const EdgeInsets.all(16),
    this.color,
    this.colorBorde,
  });

  final Widget hijo;

  /// Borde naranja de dos píxeles: reservado a lo que encabeza una pantalla.
  final bool destacado;
  final bool conFranja;
  final EdgeInsets relleno;
  final Color? color;
  final Color? colorBorde;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color ?? AppColores.superficie,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorBorde ?? (destacado ? AppColores.naranja : AppColores.borde),
            width: destacado ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (conFranja) const FranjaPeligro(),
            Padding(padding: relleno, child: hijo),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta de campo: versalitas monoespaciadas, como en el formato impreso.
class EtiquetaCampo extends StatelessWidget {
  const EtiquetaCampo(this.texto, {super.key, this.color, this.obligatorio = false});

  final String texto;
  final Color? color;
  final bool obligatorio;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: texto.toUpperCase(),
        style: AppTipografia.etiqueta(color: color),
        children: obligatorio
            ? [TextSpan(text: ' *', style: AppTipografia.etiqueta(color: AppColores.naranja))]
            : null,
      ),
    );
  }
}

/// Par etiqueta/valor, la unidad de lectura de las fichas técnicas.
class DatoEtiquetado extends StatelessWidget {
  const DatoEtiquetado({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.colorValor,
    this.enLinea = false,
  });

  final String etiqueta;
  final String valor;
  final Color? colorValor;

  /// En línea para las fichas técnicas, apilado para las rejillas de cabecera.
  final bool enLinea;

  @override
  Widget build(BuildContext context) {
    final textoEtiqueta = EtiquetaCampo(etiqueta);
    final textoValor = Text(
      valor,
      style: AppTipografia.dato(peso: FontWeight.w700, color: colorValor),
    );

    if (!enLinea) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [textoEtiqueta, const SizedBox(height: 3), textoValor],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: textoEtiqueta),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Align(alignment: Alignment.centerRight, child: textoValor),
          ),
        ],
      ),
    );
  }
}

/// Píldora de dato: códigos, insumos, incompatibilidades y estados.
class Pildora extends StatelessWidget {
  const Pildora(
    this.texto, {
    super.key,
    this.color = AppColores.texto,
    this.fondo = AppColores.superficieAlta,
    this.borde,
    this.icono,
    this.alFinal,
  });

  final String texto;
  final Color color;
  final Color fondo;
  final Color? borde;
  final IconData? icono;

  /// Acción al final de la píldora, para poder quitarla.
  final Widget? alFinal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10, 5, alFinal != null ? 4 : 10, 5),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borde ?? AppColores.borde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              texto,
              style: AppTipografia.dato(tam: 11, peso: FontWeight.w700, color: color),
            ),
          ),
          if (alFinal != null) alFinal!,
        ],
      ),
    );
  }
}

/// Aviso de bloque: instrucciones de manejo, incompatibilidades y errores.
class Aviso extends StatelessWidget {
  const Aviso({
    super.key,
    required this.titulo,
    required this.cuerpo,
    this.icono = Icons.info_outline,
    this.color = AppColores.naranja,
    this.fondo,
  });

  final String titulo;
  final Widget cuerpo;
  final IconData icono;
  final Color color;
  final Color? fondo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fondo ?? AppColores.superficieAlta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 17, color: color),
              const SizedBox(width: 8),
              Expanded(child: EtiquetaCampo(titulo, color: color)),
            ],
          ),
          const SizedBox(height: 10),
          cuerpo,
        ],
      ),
    );
  }
}

/// Distintivo del nivel de confianza de una clasificación.
class DistintivoConfianza extends StatelessWidget {
  const DistintivoConfianza(this.confianza, {super.key});

  final String confianza;

  @override
  Widget build(BuildContext context) {
    final color = AppColores.deConfianza(confianza);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColores.fondoDeConfianza(confianza),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        'CONFIANZA: ${confianza.toUpperCase()}',
        style: AppTipografia.etiqueta(tam: 10, color: color),
      ),
    );
  }
}

/// Estado vacío con su acción, en lugar de una lista en blanco.
class SinContenido extends StatelessWidget {
  const SinContenido({
    super.key,
    required this.icono,
    required this.mensaje,
    this.accion,
  });

  final IconData icono;
  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Panel(
      relleno: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      hijo: Column(
        children: [
          Icon(icono, size: 40, color: AppColores.naranja),
          const SizedBox(height: 14),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: AppTipografia.dato(color: AppColores.textoTenue),
          ),
          if (accion != null) ...[const SizedBox(height: 18), accion!],
        ],
      ),
    );
  }
}

/// Cabecera de pantalla con la marca y el título, como en la maqueta.
class Encabezado extends StatelessWidget implements PreferredSizeWidget {
  const Encabezado({
    super.key,
    required this.titulo,
    this.marca,
    this.alVolver,
    this.acciones = const [],
  });

  final String titulo;

  /// Línea superior en naranja: la marca, o la visita en curso.
  final String? marca;
  final VoidCallback? alVolver;
  final List<Widget> acciones;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      leading: alVolver == null
          ? null
          : IconButton(
              onPressed: alVolver,
              icon: const Icon(Icons.arrow_back),
              color: AppColores.naranja,
              tooltip: 'Atrás',
            ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (marca != null)
            Text(
              marca!.toUpperCase(),
              style: AppTipografia.etiqueta(tam: 9, color: AppColores.naranja),
              overflow: TextOverflow.ellipsis,
            ),
          Text(
            titulo.toUpperCase(),
            style: AppTipografia.titulo(tam: 15),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: acciones,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
    );
  }
}
