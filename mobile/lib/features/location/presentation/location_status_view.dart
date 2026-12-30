import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../../../shared/components/module_status_tile.dart';
import '../../../shared/widgets/app_card.dart';

class LocationStatusView extends ConsumerWidget {
  const LocationStatusView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gps_fixed_outlined, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Localização & Permissões GPS',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Sinal real ainda não ativado na Etapa 1. Nenhuma coordenada simulada é exibida; estados previstos: exata, estimada, baixa precisão e sem sinal.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ModuleStatusTile(
          title: 'Rastreamento GPS em Primeiro Plano',
          subtitle:
              'Permissão solicitada com explicação clara antes da captura de posição.',
          stageLabel: 'Pendente',
          isEnabled: flags.enableLocationTracking,
        ),
        ModuleStatusTile(
          title: 'Foreground Service de Navegação',
          subtitle:
              'Ativado apenas durante navegação ativa com tela bloqueada.',
          stageLabel: 'Pendente',
          isEnabled: flags.enableForegroundNavigationService,
        ),
      ],
    );
  }
}
