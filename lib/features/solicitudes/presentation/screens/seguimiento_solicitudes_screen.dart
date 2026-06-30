import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../states/solicitud_state.dart';
import '../viewmodels/solicitud_viewmodel.dart';
import '../widgets/solicitud_card.dart';

class SeguimientoSolicitudesScreen extends ConsumerStatefulWidget {
  const SeguimientoSolicitudesScreen({super.key});

  @override
  ConsumerState<SeguimientoSolicitudesScreen> createState() =>
      _SeguimientoSolicitudesScreenState();
}

class _SeguimientoSolicitudesScreenState
    extends ConsumerState<SeguimientoSolicitudesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(solicitudViewModelProvider.notifier).cargarMisSolicitudes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(solicitudViewModelProvider);
    final vm = ref.read(solicitudViewModelProvider.notifier);

    ref.listen(solicitudViewModelProvider, (previous, next) {
      if (next.uiEstado == SolicitudUiEstado.sesionExpirada) {
        context.go('/login');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis solicitudes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: vm.cargarMisSolicitudes,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.santanderRed,
        foregroundColor: AppColors.white,
        onPressed: () => context.push('/solicitudes/nueva'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva solicitud'),
      ),
      body: SafeArea(
        child: _buildBody(context, state, vm),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SolicitudState state,
    SolicitudViewModel vm,
  ) {
    if (state.cargandoLista &&
        state.solicitudes.isEmpty &&
        state.uiEstado == SolicitudUiEstado.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.mensaje != null && state.solicitudes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppColors.santanderRed),
              const SizedBox(height: 16),
              Text(
                state.mensaje!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: vm.cargarMisSolicitudes,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.solicitudes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description_outlined,
                size: 56,
                color: AppColors.darkGray.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16),
              Text(
                'Aún no tiene solicitudes de crédito',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Solicite un préstamo y haga seguimiento de su expediente aquí.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.darkGray.withValues(alpha: 0.7),
                    ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.push('/solicitudes/nueva'),
                icon: const Icon(Icons.add),
                label: const Text('Solicitar préstamo'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.cargarMisSolicitudes,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: state.solicitudes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return SolicitudCard(solicitud: state.solicitudes[index]);
        },
      ),
    );
  }
}
