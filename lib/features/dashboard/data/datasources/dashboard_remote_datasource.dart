import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/dashboard_alerta_model.dart';
import '../../domain/models/dashboard_campana_model.dart';
import '../../domain/models/dashboard_cliente_model.dart';
import '../../domain/models/dashboard_credito_model.dart';
import '../../domain/models/dashboard_estado_derivado.dart';
import '../../domain/models/dashboard_resumen_model.dart';
import '../../domain/dashboard_constants.dart';
import '../models/dashboard_mapper_data.dart';

class DashboardRemoteDatasource {
  DashboardRemoteDatasource(this._client);

  final SupabaseClient _client;

  Future<DashboardClienteModel?> obtenerCliente(String clienteId) async {
    final response = await _client
        .from('clientes')
        .select(
          'id, nombres, apellidos, numero_documento, telefono, email, estado',
        )
        .eq('id', clienteId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return DashboardMapperData.toClienteModel(response);
  }

  Future<List<DashboardCreditoModel>> obtenerCreditos(String clienteId) async {
    final response = await _client
        .from('creditos')
        .select(
          '''
          id,
          numero_credito,
          producto,
          estado,
          saldo_actual,
          monto_desembolsado,
          dias_mora,
          monto_vencido,
          fecha_vencimiento
          ''',
        )
        .eq('cliente_id', clienteId);

    return response
        .map(DashboardMapperData.toCreditoModel)
        .toList(growable: false);
  }

  Future<List<DashboardCampanaModel>> obtenerCampanas(String clienteId) async {
    final response = await _client
        .from('campanas_activas')
        .select(
          '''
          id,
          tipo,
          monto_ofertado,
          fecha_vencimiento,
          activa,
          gestionada
          ''',
        )
        .eq('cliente_id', clienteId)
        .eq('activa', true)
        .limit(DashboardConstants.maxCampanasDashboard);

    return response
        .map(DashboardMapperData.toCampanaModel)
        .toList(growable: false);
  }

  Future<List<DashboardAlertaModel>> obtenerAlertas(String clienteId) async {
    final response = await _client
        .from('alertas_cartera')
        .select(
          '''
          id,
          tipo_alerta,
          mensaje,
          leida,
          created_at
          ''',
        )
        .eq('cliente_id', clienteId)
        .order('created_at', ascending: false)
        .limit(DashboardConstants.maxAlertasDashboard);

    return response
        .map(DashboardMapperData.toAlertaModel)
        .toList(growable: false);
  }

  Future<DashboardResumenModel> obtenerDashboard(String clienteId) async {
    final results = await Future.wait([
      obtenerCliente(clienteId),
      obtenerCreditos(clienteId),
      obtenerCampanas(clienteId),
      obtenerAlertas(clienteId),
    ]);

    final cliente = results[0] as DashboardClienteModel?;
    final creditos = results[1] as List<DashboardCreditoModel>;
    final campanas = results[2] as List<DashboardCampanaModel>;
    final alertas = results[3] as List<DashboardAlertaModel>;

    return DashboardMapperData.toDashboardResumen(
      cliente: cliente,
      creditos: creditos,
      campanas: campanas,
      alertas: alertas,
      estado: DashboardEstadoDerivado.actualizado,
    );
  }
}
