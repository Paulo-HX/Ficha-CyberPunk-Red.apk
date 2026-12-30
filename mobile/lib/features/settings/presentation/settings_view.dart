import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../../../shared/components/module_status_tile.dart';
import '../../../shared/widgets/app_card.dart';
import '../../map_skins/domain/active_map_skin_controller.dart';
import '../../map_skins/presentation/map_skins_gallery_page.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvironmentProvider);
    final flags = ref.watch(featureFlagsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final skinsState = ref.watch(activeMapSkinControllerProvider);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Aparência de Condução',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<ThemeMode>(
                segments: const <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    label: Text('Auto'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    label: Text('Dia'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    label: Text('Noite'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: <ThemeMode>{themeMode},
                onSelectionChanged: (Set<ThemeMode> selection) {
                  if (selection.isNotEmpty) {
                    ref.read(themeModeProvider.notifier).setMode(selection.first);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Estilo Visual do Mapa (Map Skins)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Skin ativa: ${skinsState.activeSkin.name} (${skinsState.activeSkin.category.label})',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          const MapSkinsGalleryPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.palette_outlined),
                label: const Text('Personalizar Estilo do Mapa'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Ambiente de Execução',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text('Perfil ativo: ${env.label}'),
              const SizedBox(height: 4),
              Text(
                'Logs de depuração: ${env.enableDebugLogs ? "Ativos" : "Restritos (Produção)"}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ModuleStatusTile(
          title: 'Rastreamento GPS em Primeiro Plano',
          subtitle:
              'Solicitação de permissão apenas quando ativado na etapa correspondente.',
          stageLabel: 'Núcleo',
          isEnabled: flags.enableLocationTracking,
        ),
        ModuleStatusTile(
          title: 'Navegação e Recuperação de Sessão',
          subtitle: 'Contratos preparados sem serviços pagos habilitados.',
          stageLabel: 'Núcleo',
          isEnabled: flags.enableSessionRecovery,
        ),
      ],
    );
  }
}
