import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_card.dart';
import '../../../gamification/data/gamification_repository.dart';
import '../../../gamification/domain/gamification_engine.dart';
import '../../../gamification/presentation/gamification_hub_page.dart';
import '../../domain/active_map_skin_controller.dart';
import '../../domain/map_skin.dart';
import 'widgets/map_skin_emblem.dart';
import 'widgets/map_skin_preview.dart';

class MapSkinsGalleryPage extends ConsumerStatefulWidget {
  const MapSkinsGalleryPage({super.key});

  @override
  ConsumerState<MapSkinsGalleryPage> createState() =>
      _MapSkinsGalleryPageState();
}

class _MapSkinsGalleryPageState extends ConsumerState<MapSkinsGalleryPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(activeMapSkinControllerProvider.notifier).initialize(),
    );
  }

  Future<void> _onSelectSkin(String skinId, bool allowed) async {
    if (!allowed) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              const GamificationHubPage(initialTabIndex: 2),
        ),
      );
      return;
    }
    await ref.read(activeMapSkinControllerProvider.notifier).selectSkin(skinId);
    if (!mounted) return;
    final state = ref.read(activeMapSkinControllerProvider);
    final message = state.feedbackMessage;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final skinsState = ref.watch(activeMapSkinControllerProvider);
    final gamificationState = ref.watch(gamificationControllerProvider);
    final controller = ref.read(activeMapSkinControllerProvider.notifier);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final coreSkins = skinsState.availableSkins
        .where((MapSkin s) => s.collection == MapSkinCollection.core)
        .toList();
    final openWorldSkins = skinsState.availableSkins
        .where((MapSkin s) => s.collection == MapSkinCollection.openWorld)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personalização do Mapa'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Estilos Visuais (Map Skins)',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Escolha uma identidade visual original para o estilo do mapa. Nesta etapa, os previews representam composições cartográficas fictícias offline, sem alterar o mapa real da navegação.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Visualização do preview:',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      SegmentedButton<Brightness>(
                        segments: const <ButtonSegment<Brightness>>[
                          ButtonSegment<Brightness>(
                            value: Brightness.light,
                            label: Text('Dia'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment<Brightness>(
                            value: Brightness.dark,
                            label: Text('Noite'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: <Brightness>{skinsState.previewBrightness},
                        onSelectionChanged: (Set<Brightness> selected) {
                          if (selected.isNotEmpty) {
                            controller.setPreviewBrightness(selected.first);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.palette_outlined, color: colors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Skin ativa: ${skinsState.activeSkin.name}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                skinsState.activeSkin.collection.label,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!skinsState.activeSkin.isDefault)
                          TextButton(
                            onPressed: () async {
                              await controller.restoreDefault();
                              if (!context.mounted) return;
                              final msg = ref
                                  .read(activeMapSkinControllerProvider)
                                  .feedbackMessage;
                              if (msg != null) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(SnackBar(content: Text(msg)));
                              }
                            },
                            child: const Text('Restaurar Padrão'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _CollectionHeader(
              title: 'Estilos Base',
              subtitle:
                  'Quatro skins principais preservadas com Standard como padrão e fallback.',
            ),
            const SizedBox(height: 12),
            for (final MapSkin skin in coreSkins)
              _MapSkinCard(
                skin: skin,
                brightness: skinsState.previewBrightness,
                isSelected: skinsState.activeSkin.id == skin.id,
                isUnlocked: GamificationEngine.skinAccess(
                  gamificationState,
                  skin.id,
                ).allowed,
                onSelect: () => _onSelectSkin(
                  skin.id,
                  GamificationEngine.skinAccess(
                    gamificationState,
                    skin.id,
                  ).allowed,
                ),
              ),
            const SizedBox(height: 12),
            const _CollectionHeader(
              title: 'Open World Collection',
              subtitle:
                  'Oito mundos fictícios originais com emblemas exclusivos e paletas calibradas.',
            ),
            const SizedBox(height: 12),
            for (final MapSkin skin in openWorldSkins)
              _MapSkinCard(
                skin: skin,
                brightness: skinsState.previewBrightness,
                isSelected: skinsState.activeSkin.id == skin.id,
                isUnlocked: GamificationEngine.skinAccess(
                  gamificationState,
                  skin.id,
                ).allowed,
                onSelect: () => _onSelectSkin(
                  skin.id,
                  GamificationEngine.skinAccess(
                    gamificationState,
                    skin.id,
                  ).allowed,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CollectionHeader extends StatelessWidget {
  const _CollectionHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapSkinCard extends StatelessWidget {
  const _MapSkinCard({
    required this.skin,
    required this.brightness,
    required this.isSelected,
    required this.isUnlocked,
    required this.onSelect,
  });

  final MapSkin skin;
  final Brightness brightness;
  final bool isSelected;
  final bool isUnlocked;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = skin.appearance.forBrightness(brightness);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      color: palette.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? palette.accent : palette.cardBorder,
          width: isSelected ? 2.4 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MapSkinPreview(
                palette: palette,
                brightness: brightness,
                layout: skin.previewLayout,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  MapSkinEmblem(
                    layout: skin.previewLayout,
                    size: 44,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          skin.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          skin.category.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.accent),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: palette.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Selecionada',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.accent.withValues(alpha: 0.18),
                        foregroundColor: palette.textPrimary,
                      ),
                      onPressed: onSelect,
                      child: Text(isUnlocked ? 'Selecionar' : 'Desbloquear'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                skin.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
