import 'package:get/get.dart';

import '../models/registro.dart';
import '../models/residuo.dart';
import 'registro_service.dart';

/// La visita en curso y el residuo que se está mirando.
///
/// Es el estado que hace posible la ganancia central de la Fase 9: **un
/// registro con N residuos en una sola sesión**. Con los formularios de Google
/// había que llenar la cabecera, esperar el correo con el `Id_Registro` y
/// pegarlo a mano en cada envase; aquí la visita se abre una vez y vive aquí
/// mientras se recorre el laboratorio.
///
/// Es un `GetxService` permanente, no un controlador de pantalla: la visita
/// tiene que sobrevivir a que se navegue entre el asistente, la propuesta y el
/// acopio.
class SesionService extends GetxService {
  SesionService({RegistroService? servicio})
      : servicio = servicio ?? RegistroService();

  final RegistroService servicio;

  static SesionService get to => Get.find();

  /// Visita abierta. Nula mientras no se haya abierto ninguna.
  final Rxn<Registro> visita = Rxn<Registro>();

  /// Residuos declarados en la visita en curso, del último al primero.
  final RxList<Residuo> residuos = <Residuo>[].obs;

  /// El residuo que miran las pantallas de propuesta, kardex y etiqueta.
  final Rxn<Residuo> seleccionado = Rxn<Residuo>();

  /// Quién elabora la declaración. Se arrastra de la cabecera para no volver a
  /// pedirlo en cada revisión de categoría.
  String get revisor => visita.value?.elaboradoPor ?? visita.value?.responsableEncargado ?? 'CSBQR';

  bool get hayVisitaAbierta => visita.value != null;

  Future<void> abrir(Registro registro) async {
    visita.value = registro;
    residuos.clear();
    seleccionado.value = null;
    await refrescar();
  }

  void cerrar() {
    visita.value = null;
    residuos.clear();
    seleccionado.value = null;
  }

  /// Vuelve a leer la visita del backend.
  ///
  /// La lista se rehace desde el servidor y no se parchea en memoria: es el
  /// backend quien asigna los códigos definitivos y quien sabe el estado real
  /// de cada residuo.
  Future<void> refrescar() async {
    final actual = visita.value;
    if (actual == null) return;

    final completa = await servicio.obtenerVisita(actual.idRegistro);
    visita.value = completa;
    residuos.assignAll(completa.residuos.reversed);

    // Si había un residuo seleccionado, se apunta a su versión recién leída.
    final elegido = seleccionado.value;
    if (elegido != null) {
      seleccionado.value = residuos.firstWhereOrNull((r) => r.idResiduo == elegido.idResiduo);
    }
  }

  void seleccionar(Residuo residuo) => seleccionado.value = residuo;

  /// Sustituye un residuo por su versión actualizada tras revisar la categoría.
  void actualizar(Residuo residuo) {
    final indice = residuos.indexWhere((r) => r.idResiduo == residuo.idResiduo);
    if (indice >= 0) residuos[indice] = residuo;
    if (seleccionado.value?.idResiduo == residuo.idResiduo) {
      seleccionado.value = residuo;
    }
  }

  /// Residuos de la visita cuya propuesta nadie ha revisado todavía.
  List<Residuo> get pendientesDeRevision =>
      residuos.where((r) => r.pendienteDeRevision).toList();
}
