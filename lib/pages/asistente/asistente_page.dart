import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/campos.dart';
import '../../components/piezas.dart';
import '../../configs/tema.dart';
import '../../models/catalogos.dart';
import '../../models/persona.dart';
import 'asistente_controller.dart';

/// Asistente de captura de un envase, en tres pasos.
class AsistentePage extends GetView<AsistenteController> {
  const AsistentePage({super.key});

  @override
  Widget build(BuildContext context) {
    final visita = controller.sesion.visita.value;

    return Scaffold(
      appBar: Encabezado(
        titulo: 'Declarar residuo',
        marca: visita == null ? null : 'Visita ${visita.idRegistro}',
        alVolver: controller.retroceder,
      ),
      bottomNavigationBar: const _BarraDePasos(),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            const _ContextoVisita(),
            const SizedBox(height: 16),
            const _IndicadorDePaso(),
            const SizedBox(height: 18),
            if (controller.error.value != null) ...[
              Aviso(
                titulo: 'Falta algo',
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
            switch (controller.paso.value) {
              1 => const _Paso1(),
              2 => const _Paso2(),
              _ => const _Paso3(),
            },
          ],
        ),
      ),
    );
  }
}

/// Cada widget que lee un valor reactivo lleva su propio `Obx`.
///
/// No basta con que lo tenga el `ListView` que los contiene: estos widgets son
/// `const`, así que Flutter reutiliza la misma instancia y se salta su
/// reconstrucción aunque el padre sí se reconstruya. Eso dejaba el indicador
/// de paso enseñando "Paso 2 de 3" con el contenido del tercero delante.
class _ContextoVisita extends GetView<AsistenteController> {
  const _ContextoVisita();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final visita = controller.sesion.visita.value;
      if (visita == null) return const SizedBox.shrink();

      return Panel(
        colorBorde: AppColores.naranja.withValues(alpha: 0.4),
        relleno: const EdgeInsets.all(12),
        hijo: Row(
          children: [
            Expanded(
              child: DatoEtiquetado(
                etiqueta: 'Laboratorio de origen',
                valor: visita.laboratorio ?? '—',
              ),
            ),
            Expanded(
              child: DatoEtiquetado(
                etiqueta: 'Residuos ya declarados',
                valor: '${controller.sesion.residuos.length}',
                colorValor: AppColores.naranja,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _IndicadorDePaso extends GetView<AsistenteController> {
  const _IndicadorDePaso();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Paso ${controller.paso.value} de ${AsistenteController.totalPasos}',
                style: AppTipografia.etiqueta(tam: 11),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  controller.tituloDelPaso,
                  textAlign: TextAlign.end,
                  style: AppTipografia.etiqueta(tam: 11, color: AppColores.naranja),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(AsistenteController.totalPasos, (indice) {
              final alcanzado = controller.paso.value >= indice + 1;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(
                    right: indice < AsistenteController.totalPasos - 1 ? 4 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: alcanzado ? AppColores.naranja : AppColores.control,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Paso 1
// ---------------------------------------------------------------------------

class _Paso1 extends GetView<AsistenteController> {
  const _Paso1();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Panel(
          hijo: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CampoTexto(
                etiqueta: 'Nombre de la actividad',
                obligatorio: true,
                controlador: controller.actividad,
                pista: 'ej. Titulación ácido-base',
              ),
              const SizedBox(height: 8),
              Text(
                'Es el campo que más veces se quedó vacío en el histórico: '
                '70 registros lo anotan como incidencia.',
                style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Conmutador(
                  etiqueta: 'Origen',
                  opciones: controller.catalogos.origenes,
                  valor: controller.origen.value,
                  alElegir: (valor) => controller.origen.value = valor,
                ),
              ),
              const SizedBox(height: 16),
              CampoTexto(
                etiqueta: 'Nombre descriptivo del residuo',
                obligatorio: true,
                controlador: controller.descripcion,
                lineas: 2,
                pista: 'ej. Solución residual de ácido sulfúrico 98%',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _Insumos(),
        const SizedBox(height: 16),
        const _Indicadores(),
        const SizedBox(height: 16),
        Panel(
          color: AppColores.superficieAlta,
          hijo: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Selector<Persona>(
                  etiqueta: 'Responsable de la generación de este residuo',
                  obligatorio: true,
                  opciones: controller.generadores,
                  valor: controller.responsable.value,
                  textoDe: (p) => p.nombre,
                  alElegir: (p) => controller.responsable.value = p,
                ),
                const SizedBox(height: 8),
                Text(
                  'No es el encargado del laboratorio '
                  '(${controller.sesion.visita.value?.responsableEncargado ?? "—"}), '
                  'sino quien generó este envase en concreto.',
                  style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Insumos extends GetView<AsistenteController> {
  const _Insumos();

  @override
  Widget build(BuildContext context) {
    return Panel(
      hijo: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: EtiquetaCampo('Insumos y componentes químicos',
                      color: AppColores.naranja),
                ),
                Text(
                  '${controller.insumos.length}',
                  style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'De aquí sale la categoría propuesta. Sin insumos reconocibles, el '
              'residuo se clasifica como no identificado y sube al CSBQR.',
              style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.nuevoInsumo,
                    onSubmitted: (_) => controller.agregarInsumo(),
                    textInputAction: TextInputAction.done,
                    style: AppTipografia.dato(tam: 13),
                    decoration: const InputDecoration(
                      hintText: 'ej. ácido nítrico, isopropanol…',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: controller.agregarInsumo,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(64, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text('AÑADIR'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (controller.insumos.isEmpty)
              Text(
                'Sin insumos declarados.',
                style: AppTipografia.dato(
                  tam: 11,
                  color: AppColores.peligro,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.insumos
                    .map(
                      (insumo) => Pildora(
                        insumo,
                        borde: AppColores.naranja.withValues(alpha: 0.5),
                        alFinal: IconButton(
                          onPressed: () => controller.quitarInsumo(insumo),
                          icon: const Icon(Icons.close, size: 13),
                          color: AppColores.peligro,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _Indicadores extends GetView<AsistenteController> {
  const _Indicadores();

  @override
  Widget build(BuildContext context) {
    return Panel(
      hijo: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EtiquetaCampo('Indicadores explícitos de peligrosidad'),
            const SizedBox(height: 6),
            Text(
              'Marcar uno fija la categoría con confianza alta: quien tiene el '
              'envase delante lo sabe mejor que cualquier deducción.',
              style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
            ),
            const SizedBox(height: 12),
            for (final opcion in Indicador.values) ...[
              InterruptorIndicador(
                texto: opcion.texto,
                icono: opcion.icono,
                activo: controller.indicador.value == opcion,
                alPulsar: () => controller.alternarIndicador(opcion),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Paso 2
// ---------------------------------------------------------------------------

class _Paso2 extends GetView<AsistenteController> {
  const _Paso2();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Panel(
          conFranja: true,
          hijo: Obx(
            () => Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: AppColores.hueco,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColores.borde),
                  ),
                  child: Column(
                    children: [
                      const EtiquetaCampo('Peso neto calculado'),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            controller.netoKg.value.toStringAsFixed(3),
                            style: AppTipografia.lectura(),
                          ),
                          const SizedBox(width: 8),
                          Text('Kg', style: AppTipografia.dato(tam: 16, peso: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '(peso bruto − tara) ÷ 1000',
                        style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CampoNumero(
                        etiqueta: 'Peso bruto',
                        obligatorio: true,
                        sufijo: 'g',
                        controlador: controller.pesoBruto,
                        alCambiar: (_) => controller.recalcularNeto(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CampoNumero(
                        etiqueta: 'Tara del envase',
                        sufijo: 'g',
                        controlador: controller.tara,
                        alCambiar: (_) => controller.recalcularNeto(),
                      ),
                    ),
                  ],
                ),
                if (controller.taraSuperaAlBruto) ...[
                  const SizedBox(height: 14),
                  Aviso(
                    titulo: 'Revise el pesaje',
                    icono: Icons.scale_outlined,
                    color: AppColores.peligro,
                    fondo: AppColores.peligroFondo,
                    cuerpo: Text(
                      'La tara supera al peso bruto. Es lo que ocurre al '
                      'intercambiar los dos campos.',
                      style: AppTipografia.dato(tam: 11, color: AppColores.peligro),
                    ),
                  ),
                ],
                if (controller.catalogos.exigirPesajeEnKg) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Toda declaración se pesa en balanza y se declara en '
                    'kilogramos. Es la regla del CSBQR.',
                    style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          hijo: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Selector<TipoEnvase>(
                  etiqueta: 'Tipo de envase',
                  opciones: controller.catalogos.tiposEnvase,
                  valor: controller.envase.value,
                  textoDe: (e) => e.nombre,
                  alElegir: (e) => controller.envase.value = e,
                ),
                const SizedBox(height: 18),
                const EtiquetaCampo('Dimensiones del envase'),
                const SizedBox(height: 4),
                Text(
                  'Van a la página 2 del formato, junto a la fotografía.',
                  style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: CampoNumero(
                        etiqueta: 'Ancho',
                        sufijo: 'cm',
                        controlador: controller.ancho,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoNumero(
                        etiqueta: 'Altura',
                        sufijo: 'cm',
                        controlador: controller.alto,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoNumero(
                        etiqueta: 'Fondo',
                        sufijo: 'cm',
                        controlador: controller.profundidad,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Paso 3
// ---------------------------------------------------------------------------

class _Paso3 extends GetView<AsistenteController> {
  const _Paso3();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Panel(
          hijo: Obx(
            () => Conmutador(
              etiqueta: 'Estado físico',
              opciones: controller.catalogos.estadosFisicos,
              valor: controller.estadoFisico.value,
              alElegir: (valor) => controller.estadoFisico.value = valor,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          hijo: Obx(
            () => EscalaPh(
              valor: controller.ph.value,
              alCambiar: (valor) => controller.ph.value = valor,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _Fotografia(),
      ],
    );
  }
}

class _Fotografia extends GetView<AsistenteController> {
  const _Fotografia();

  @override
  Widget build(BuildContext context) {
    return Panel(
      hijo: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EtiquetaCampo('Fotografía del envase'),
            const SizedBox(height: 4),
            Text(
              'La cámara ya está en la mano de quien declara. Antes había que '
              'subirla a Drive aparte y bajarla al generar el formato.',
              style: AppTipografia.dato(tam: 10, color: AppColores.textoTenue),
            ),
            const SizedBox(height: 14),
            if (controller.foto.value != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      controller.foto.value!,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (controller.subiendoFoto.value)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.black.withValues(alpha: 0.7),
                      child: IconButton(
                        onPressed: controller.quitarFoto,
                        icon: const Icon(Icons.close, size: 15),
                        color: Colors.white,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _BotonFoto(
                      icono: Icons.photo_camera_outlined,
                      texto: 'Tomar foto',
                      alPulsar: () => controller.capturarFoto(desdeCamara: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BotonFoto(
                      icono: Icons.photo_library_outlined,
                      texto: 'Elegir de galería',
                      alPulsar: () => controller.capturarFoto(desdeCamara: false),
                    ),
                  ),
                ],
              ),
            if (controller.fotoUrl.value != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.cloud_done_outlined, size: 14, color: AppColores.seguro),
                  const SizedBox(width: 6),
                  Text(
                    'Fotografía guardada en el servidor',
                    style: AppTipografia.dato(tam: 10, color: AppColores.seguro),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BotonFoto extends StatelessWidget {
  const _BotonFoto({required this.icono, required this.texto, required this.alPulsar});

  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alPulsar,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppColores.fondo,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColores.bordeMarcado),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 26, color: AppColores.naranja),
            const SizedBox(height: 8),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botonera fija de navegación entre pasos.
class _BarraDePasos extends GetView<AsistenteController> {
  const _BarraDePasos();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        decoration: const BoxDecoration(
          color: AppColores.fondo,
          border: Border(top: BorderSide(color: AppColores.borde)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: controller.guardando.value ? null : controller.retroceder,
                    child: Text(controller.paso.value > 1 ? 'ATRÁS' : 'CANCELAR'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: controller.guardando.value ? null : controller.avanzar,
                    child: controller.guardando.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColores.sobreNaranja,
                            ),
                          )
                        : Text(
                            controller.paso.value < AsistenteController.totalPasos
                                ? 'SIGUIENTE'
                                : 'GUARDAR Y VER PROPUESTA',
                          ),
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
