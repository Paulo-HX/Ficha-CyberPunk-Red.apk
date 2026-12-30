import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../../../shared/components/module_status_tile.dart';
import '../../../shared/widgets/app_card.dart';

class NavigationPlaceholderView extends ConsumerWidget {
  const NavigationPlaceholderView({super.key});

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
                  Icon(Icons.navigation_outlined, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Navegação Curva a Curva',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'A orientação real depende da prova técnica obrigatória do plugin google_navigation_flutter (mapa, voz, tela bloqueada, recálculo e perda de conexão) com fallback nativo Kotlin pronto via MethodChannel.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ModuleStatusTile(
          title: 'Motor de Navegação (NavigationProvider)',
          subtitle: 'Contrato tipado aguardando prova técnica e autorização de API.',
          stageLabel: 'PoC Etapa 2',
          isEnabled: flags.enableGoogleNavigationPlugin,
        ),
        ModuleStatusTile(
          title: 'Recuperação de Sessão de Viagem',
          subtitle: 'Contrato local pronto para retomar destino ativo após reinício.',
          stageLabel: 'Contrato',
          isEnabled: flags.enableSessionRecovery,
        ),
      ],
    );
  }
}
