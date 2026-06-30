import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/solicitud_constants.dart';
import '../states/solicitud_state.dart';
import '../viewmodels/solicitud_viewmodel.dart';
import '../widgets/solicitud_simulacion_card.dart';

class NuevaSolicitudScreen extends ConsumerStatefulWidget {
  const NuevaSolicitudScreen({super.key});

  @override
  ConsumerState<NuevaSolicitudScreen> createState() =>
      _NuevaSolicitudScreenState();
}

class _NuevaSolicitudScreenState extends ConsumerState<NuevaSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _destinoController;
  late final TextEditingController _tipoNegocioController;
  late final TextEditingController _nombreNegocioController;

  @override
  void initState() {
    super.initState();
    _destinoController = TextEditingController();
    _tipoNegocioController = TextEditingController();
    _nombreNegocioController = TextEditingController();
  }

  @override
  void dispose() {
    _destinoController.dispose();
    _tipoNegocioController.dispose();
    _nombreNegocioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(solicitudViewModelProvider);
    final vm = ref.read(solicitudViewModelProvider.notifier);

    ref.listen(solicitudViewModelProvider, (previous, next) {
      if (next.uiEstado == SolicitudUiEstado.exito &&
          next.ultimaSolicitud != null) {
        _mostrarConfirmacion(context, next);
      }
      if (next.uiEstado == SolicitudUiEstado.sesionExpirada) {
        context.go('/login');
      }
    });

    final currency = NumberFormat.currency(locale: 'es_PE', symbol: 'S/');
    final isEnviando = state.uiEstado == SolicitudUiEstado.enviando;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitar préstamo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () => context.push('/solicitudes/seguimiento'),
            child: const Text('Mis solicitudes'),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.mensaje != null &&
                  state.uiEstado != SolicitudUiEstado.exito)
                _ErrorBanner(message: state.mensaje!),
              Text(
                'Monto solicitado: ${currency.format(state.monto)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Slider(
                value: state.monto.clamp(
                  SolicitudConstants.montoMinimo,
                  SolicitudConstants.montoMaximo,
                ),
                min: SolicitudConstants.montoMinimo,
                max: SolicitudConstants.montoMaximo,
                divisions: 99,
                activeColor: AppColors.santanderRed,
                label: currency.format(state.monto),
                onChanged: isEnviando ? null : vm.actualizarMonto,
              ),
              const SizedBox(height: 8),
              Text(
                'Plazo (meses)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: SolicitudConstants.plazosMeses.map((plazo) {
                  final selected = state.plazoMeses == plazo;
                  return ChoiceChip(
                    label: Text('$plazo'),
                    selected: selected,
                    selectedColor:
                        AppColors.santanderRed.withValues(alpha: 0.15),
                    onSelected: isEnviando
                        ? null
                        : (_) => vm.actualizarPlazo(plazo),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _destinoController,
                decoration: const InputDecoration(
                  labelText: 'Destino del crédito',
                  hintText: 'Ej. Capital de trabajo',
                ),
                maxLines: 2,
                onChanged: vm.actualizarDestino,
                validator: (v) => _validarCampo(v, 'El destino del crédito'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: state.garantia,
                decoration: const InputDecoration(labelText: 'Garantía'),
                items: SolicitudConstants.garantias
                    .map(
                      (g) => DropdownMenuItem(value: g.$1, child: Text(g.$2)),
                    )
                    .toList(),
                onChanged:
                    isEnviando ? null : (v) => vm.actualizarGarantia(v ?? ''),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tipoNegocioController,
                decoration: const InputDecoration(
                  labelText: 'Tipo de negocio',
                  hintText: 'Ej. Comercio minorista',
                ),
                onChanged: vm.actualizarTipoNegocio,
                validator: (v) => _validarCampo(v, 'El tipo de negocio'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreNegocioController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del negocio',
                ),
                onChanged: vm.actualizarNombreNegocio,
                validator: (v) => _validarCampo(v, 'El nombre del negocio'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Con seguro de desgravamen'),
                value: state.conDesgravamen,
                activeThumbColor: AppColors.santanderRed,
                onChanged: isEnviando ? null : vm.actualizarDesgravamen,
              ),
              if (state.mostrarSimulacion && state.cuotaSimulada != null) ...[
                const SizedBox(height: 16),
                SolicitudSimulacionCard(
                  cuotaEstimada: state.cuotaSimulada!,
                  plazoMeses: state.plazoMeses,
                  teaReferencial: SolicitudConstants.teaReferencialSimulacion,
                ),
              ],
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: isEnviando ? null : vm.simular,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Simular cuota'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: isEnviando ? null : () => _enviar(vm),
                icon: isEnviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(isEnviando ? 'Enviando...' : 'Enviar solicitud'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validarCampo(String? value, String nombre) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$nombre es obligatorio';
    }
    if (trimmed.length < 3) {
      return '$nombre debe tener al menos 3 caracteres';
    }
    return null;
  }

  Future<void> _enviar(SolicitudViewModel vm) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await vm.enviarSolicitud();
  }

  Future<void> _mostrarConfirmacion(
    BuildContext context,
    SolicitudState state,
  ) async {
    final solicitud = state.ultimaSolicitud!;
    final currency = NumberFormat.currency(locale: 'es_PE', symbol: 'S/');
    final cuota = solicitud.cuotaEstimada ?? state.cuotaSimulada;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('¡Solicitud enviada!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Número de expediente: ${solicitud.numeroExpediente}'),
              if (cuota != null)
                Text('Cuota estimada: ${currency.format(cuota)}'),
              const SizedBox(height: 8),
              const Text(
                'Puede hacer seguimiento del estado de su solicitud en cualquier momento.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(solicitudViewModelProvider.notifier).limpiarExito();
                context.go('/solicitudes/seguimiento');
              },
              child: const Text('Ver seguimiento'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(solicitudViewModelProvider.notifier).limpiarExito();
                context.go('/dashboard');
              },
              child: const Text('Ir al dashboard'),
            ),
          ],
        );
      },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.santanderRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.santanderRed),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: AppColors.santanderRed,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
