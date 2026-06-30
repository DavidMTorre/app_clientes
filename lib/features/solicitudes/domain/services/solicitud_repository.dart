import '../models/solicitud_form_data.dart';
import '../models/solicitud_result.dart';

abstract class SolicitudRepository {
  Future<SolicitudResult> crearSolicitud(SolicitudFormData form);

  Future<SolicitudResult> obtenerMisSolicitudes();
}
