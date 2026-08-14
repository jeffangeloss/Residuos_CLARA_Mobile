import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/campos.dart';
import '../../components/navegacion.dart';
import '../../components/piezas.dart';
import '../../components/tarjeta_residuo.dart';
import '../../configs/tema.dart';
import '../../models/catalogos.dart';
import '../../models/persona.dart';
import '../../routes.dart';
import 'visita_controller.dart';

/// Pantalla inicial: abre la visita y muestra lo declarado en ella.
class VisitaPage extends GetView<VisitaController> {
  const VisitaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Encabezado(titulo: 'Registro de visita', marca: 'Sistema CLARA+ ULima'),
      bottomNavigationBar: const NavegacionInferior(rutaActual: Rutas.visita),
      body: Obx(() {
        if (controller.cargando.value && !controller.sesion.hayVisitaAbierta) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          color: AppColores.naranja,
          backgroundColor: AppColores.superficie,
          onRefresh: controller.sesion.hayVisitaAbierta
              ? controller.refrescar
              : controller.cargarDatosMaestros,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              if (controller.error.value != null) ...[
                _AvisoError(mensaje: controller.error.value!),
                const SizedBox(height: 16),
              ],
              if (!controller.sesion.hayVisitaAbierta)
                const _FormularioCabecera()
              else ...[
                const _CabeceraVisita(),
                const SizedBox(height: 16),
                const _ContadorYAccion(),
                const SizedBox(height: 20),
                const _ListaResiduos(),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _AvisoError extends StatelessWidget {
  const _AvisoError({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Aviso(
      titulo: 'No se pudo completar',
      icono: Icons.error_outline,
      color: AppColores.peligro,
      fondo: AppColores.peligroFondo,
      cuerpo: Text(mensaje, style: AppTipografia.dato(tam: 12, color: AppColores.peligro)),
    );
  }
}

/// Los datos que se llenan una sola vez por visita.
class _FormularioCabecera extends GetView<VisitaController> {
  const _FormularioCabecera();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Panel(
        destacado: true,
        conFranja: true,
        hijo: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Abrir una visita', style: AppTipografia.titulo(tam: 19)),
            const SizedBox(height: 6),
            Text(
              'Se llena una vez. Después se declaran todos los envases '
              'encontrados sin volver a escribir estos datos.',
              style: AppTipografia.cuerpo(tam: 13, color: AppColores.textoTenue),
            ),
            const SizedBox(height: 20),
            Selector<Dependencia>(
              etiqueta: 'Dependencia',
              obligatorio: true,
              opciones: controller.catalogos.dependencias,
              valor: controller.dependencia.value,
              textoDe: (d) => d.nombre,
              alElegir: controller.elegirDependencia,
            ),
            const SizedBox(height: 14),
            Selector<Laboratorio>(
              etiqueta: 'Laboratorio',
              obligatorio: true,
              opciones: controller.laboratoriosDisponibles,
              valor: controller.laboratorio.value,
              textoDe: (l) => l.nombre,
              notaDe: (l) => l.enCatalogoOficial ? null : 'Fuera del catálogo del formato 2026',
              pista: controller.dependencia.value == null
                  ? 'Elija primero la dependencia'
                  : 'Seleccione…',
              alElegir: (l) => controller.laboratorio.value = l,
            ),
            const SizedBox(height: 14),
            Selector<Persona>(
              etiqueta: 'Responsable o encargado del laboratorio',
              obligatorio: true,
              opciones: controller.encargadosDisponibles,
              valor: controller.encargado.value,
              textoDe: (p) => p.nombre,
              alElegir: (p) => controller.encargado.value = p,
            ),
            const SizedBox(height: 14),
            Selector<Persona>(
              etiqueta: 'Elaborado por (CSBQR)',
              opciones: controller.elaboradoresDisponibles,
              valor: controller.elaboradoPor.value,
              textoDe: (p) => p.nombre,
              alElegir: (p) => controller.elaboradoPor.value = p,
            ),
            const SizedBox(height: 14),
            const _SelectorFecha(),
            const SizedBox(height: 14),
            CampoTexto(
              etiqueta: 'Teléfono de contacto',
              controlador: TextEditingController(text: controller.telefono.value),
              teclado: TextInputType.phone,
              pista: 'Lo pide el formato de traslado',
              alCambiar: (valor) => controller.telefono.value = valor,
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: controller.puedeAbrir ? controller.abrirVisita : null,
              icon: controller.abriendo.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColores.sobreNaranja,
                      ),
                    )
                  : const Icon(Icons.play_arrow, size: 18),
              label: Text(controller.abriendo.value ? 'ABRIENDO…' : 'ABRIR VISITA'),
            ),
            if (controller.loQueFalta != null) ...[
              const SizedBox(height: 10),
              Text(
                controller.loQueFalta!,
                textAlign: TextAlign.center,
                style: AppTipografia.dato(tam: 11, color: AppColores.textoTenue),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectorFecha extends GetView<VisitaController> {
  const _SelectorFecha();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EtiquetaCampo('Fecha de la visita', obligatorio: true),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final elegida = await showDatePicker(
                context: context,
                initialDate: controller.fecha.value,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
              );
              if (elegida != null) controller.fecha.value = elegida;
            },
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 15, color: AppColores.naranja),
                  const SizedBox(width: 10),
                  Text(controller.fechaIso, style: AppTipografia.dato(tam: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La cabecera ya abierta, con su código de registro.
class _CabeceraVisita extends GetView<VisitaController> {
  const _CabeceraVisita();

  @override
  Widget build(BuildContext context) {
    // `Obx` propio: este widget es `const`, así que sin él Flutter reutiliza la
    // instancia y no lo reconstruye aunque cambie la visita.
    return Obx(() {
      final visita = controller.sesion.visita.value;
      if (visita == null) return const SizedBox.shrink();

      return Panel(
        destacado: true,
        conFranja: true,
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
                    const EtiquetaCampo('Código de registro de visita'),
                    const SizedBox(height: 4),
                    Text(
                      visita.idRegistro,
                      style: AppTipografia.dato(
                        tam: 18,
                        peso: FontWeight.w800,
                        color: AppColores.naranja,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _confirmarCierre(context),
                icon: const Icon(Icons.logout, size: 18),
                color: AppColores.textoTenue,
                tooltip: 'Cerrar la visita',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              DatoEtiquetado(etiqueta: 'Dependencia', valor: visita.dependencia ?? '—'),
              DatoEtiquetado(etiqueta: 'Laboratorio', valor: visita.laboratorio ?? '—'),
              DatoEtiquetado(
                etiqueta: 'Encargado del lab',
                valor: visita.responsableEncargado,
                colorValor: AppColores.peligro,
              ),
              DatoEtiquetado(
                etiqueta: 'Elaborado por',
                valor: visita.elaboradoPor ?? '—',
                colorValor: AppColores.info,
              ),
              DatoEtiquetado(etiqueta: 'Fecha', valor: visita.fecha),
              DatoEtiquetado(etiqueta: 'Teléfono', valor: visita.telefonoContacto ?? '—'),
            ],
          ),
          ],
        ),
      );
    });
  }

  Future<void> _confirmarCierre(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        backgroundColor: AppColores.superficie,
        title: Text('¿Cerrar la visita?', style: AppTipografia.titulo(tam: 17)),
        content: Text(
          'Los residuos ya declarados quedan guardados en el servidor. Cerrar '
          'la visita solo la retira de esta pantalla.',
          style: AppTipografia.cuerpo(tam: 13, color: AppColores.textoTenue),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text('Seguir aquí', style: AppTipografia.dato(color: AppColores.textoTenue)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text('Cerrar', style: AppTipografia.dato(color: AppColores.naranja)),
          ),
        ],
      ),
    );
    if (confirmado == true) controller.cerrarVisita();
  }
}

/// Cuántos residuos lleva la visita y el botón para añadir otro.
class _ContadorYAccion extends GetView<VisitaController> {
  const _ContadorYAccion();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.residuos.length;
      final pendientes = controller.sesion.pendientesDeRevision.length;

      return Panel(
        color: AppColores.superficieAlta,
        hijo: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EtiquetaCampo('Residuos declarados en esta visita'),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('$total', style: AppTipografia.lectura(tam: 30)),
                const SizedBox(width: 8),
                Text(
                  total == 1 ? 'residuo registrado' : 'residuos registrados',
                  style: AppTipografia.dato(tam: 12, color: AppColores.textoTenue),
                ),
              ],
            ),
            if (pendientes > 0) ...[
              const SizedBox(height: 10),
              Pildora(
                '$pendientes sin revisar',
                icono: Icons.pending_outlined,
                color: AppColores.naranja,
                fondo: AppColores.fondo,
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.declararResiduo,
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('AÑADIR OTRO RESIDUO'),
            ),
          ],
        ),
      );
    });
  }
}

class _ListaResiduos extends GetView<VisitaController> {
  const _ListaResiduos();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final residuos = controller.residuos;

      if (residuos.isEmpty) {
        return SinContenido(
          icono: Icons.science_outlined,
          mensaje: 'Aún no hay residuos declarados en esta visita.',
          accion: ElevatedButton(
            onPressed: controller.declararResiduo,
            child: const Text('DECLARAR EL PRIMERO'),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EtiquetaCampo('Lista de residuos del registro'),
          const SizedBox(height: 12),
          for (final residuo in residuos) ...[
            TarjetaResiduo(
              residuo: residuo,
              alPulsar: () => controller.verPropuesta(residuo),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );
    });
  }
}
