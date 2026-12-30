import 'package:atlas_navigation/core/config/app_providers.dart';
import 'package:atlas_navigation/features/map_skins/data/builtin_map_skins.dart';
import 'package:atlas_navigation/features/map_skins/data/local_map_skin_repository.dart';
import 'package:atlas_navigation/features/map_skins/domain/active_map_skin_controller.dart';
import 'package:atlas_navigation/features/map_skins/domain/map_skin.dart';
import 'package:atlas_navigation/features/map_skins/presentation/map_skins_gallery_page.dart';
import 'package:atlas_navigation/features/map_skins/presentation/widgets/map_skin_emblem.dart';
import 'package:atlas_navigation/features/map_skins/presentation/widgets/map_skin_preview.dart';
import 'package:atlas_navigation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Map Skins — 4 Estilos Base + 8 Mundos Fictícios Originais', () {
    test('preserva as 4 skins base e as 8 skins originais (sem Verde Basin)', () {
      const skins = BuiltinMapSkins.all;
      expect(skins.length, 12);
      expect(BuiltinMapSkins.core.length, 4);
      expect(BuiltinMapSkins.openWorld.length, 8);
      expect(
        BuiltinMapSkins.core.map((MapSkin s) => s.name),
        <String>[
          'Standard',
          'Urban Neon',
          'Retro Synthwave',
          'Cyber City',
        ],
      );
      expect(
        BuiltinMapSkins.openWorld.map((MapSkin s) => s.name),
        <String>[
          'Sunset Causeway',
          'Slate Harbor',
          'Obsidian Grid',
          'Azure Keys',
          'Frontier Ledger',
          'Phosphor Wastes',
          'Midnight Drift',
          'Amber Pursuit',
        ],
      );
      expect(BuiltinMapSkins.standard.isDefault, isTrue);
      expect(
        skins.where((MapSkin s) => s.isDefault).length,
        1,
      );
    });

    test('cada skin Open World usa composição e emblema exclusivos', () {
      final layouts = BuiltinMapSkins.openWorld
          .map((MapSkin s) => s.previewLayout)
          .toSet();
      expect(layouts.length, 8);
      expect(layouts.contains(MapPreviewLayout.classic), isFalse);
    });

    test('possui IDs únicos e estáveis para as 12 skins', () {
      final ids = BuiltinMapSkins.all.map((MapSkin s) => s.id).toSet();
      expect(ids.length, 12);
      expect(
        ids,
        <String>{
          'standard',
          'urban_neon',
          'retro_synthwave',
          'cyber_city',
          'sunset_causeway',
          'slate_harbor',
          'obsidian_grid',
          'azure_keys',
          'frontier_ledger',
          'phosphor_wastes',
          'midnight_drift',
          'amber_pursuit',
        },
      );
    });

    test('todas as 8 skins respeitam contraste mínimo nos modos diurno e noturno', () {
      for (final MapSkin skin in BuiltinMapSkins.all) {
        expect(
          skin.appearance.day.hasMinimumContrast(),
          isTrue,
          reason: 'Contraste diurno insuficiente na skin ${skin.id}',
        );
        expect(
          skin.appearance.night.hasMinimumContrast(),
          isTrue,
          reason: 'Contraste noturno insuficiente na skin ${skin.id}',
        );
      }
    });
  });

  group('Map Skins — Seleção, Persistência e Fallback', () {
    test('retorna Standard quando não existe seleção salva', () async {
      final store = InMemorySkinPersistenceStore();
      final repo = LocalMapSkinRepository(persistenceStore: store);

      final loaded = await repo.loadSavedOrDefault();
      expect(loaded.skin.id, BuiltinMapSkins.standardId);
      expect(loaded.usedFallback, isFalse);
    });

    test('faz fallback automático para Standard quando ID salvo é desconhecido', () async {
      final store = InMemorySkinPersistenceStore('skin_legada_inexistente');
      final repo = LocalMapSkinRepository(persistenceStore: store);

      final loaded = await repo.loadSavedOrDefault();
      expect(loaded.skin.id, BuiltinMapSkins.standardId);
      expect(loaded.usedFallback, isTrue);
      expect(await store.loadSelectedSkinId(), BuiltinMapSkins.standardId);
    });

    test('seleciona todas as 8 skins e recupera a última escolha após reiniciar estado', () async {
      final sharedStore = InMemorySkinPersistenceStore();

      for (final MapSkin skin in BuiltinMapSkins.all) {
        final container = ProviderContainer(
          overrides: [
            skinPersistenceStoreProvider.overrideWithValue(sharedStore),
          ],
        );

        final controller = container.read(activeMapSkinControllerProvider.notifier);
        await controller.initialize();
        await controller.selectSkin(skin.id);

        final currentState = container.read(activeMapSkinControllerProvider);
        expect(currentState.activeSkin.id, skin.id);
        expect(currentState.recoveredWithFallback, isFalse);
        expect(await sharedStore.loadSelectedSkinId(), skin.id);
        container.dispose();

        final reopenedContainer = ProviderContainer(
          overrides: [
            skinPersistenceStoreProvider.overrideWithValue(sharedStore),
          ],
        );
        await reopenedContainer
            .read(activeMapSkinControllerProvider.notifier)
            .initialize();
        final recoveredState =
            reopenedContainer.read(activeMapSkinControllerProvider);
        expect(recoveredState.activeSkin.id, skin.id);
        reopenedContainer.dispose();
      }
    });

    test('selectSkin com ID inválido restaura Standard e informa fallback', () async {
      final store = InMemorySkinPersistenceStore(BuiltinMapSkins.obsidianGridId);
      final container = ProviderContainer(
        overrides: [
          skinPersistenceStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(activeMapSkinControllerProvider.notifier);
      await controller.initialize();
      expect(
        container.read(activeMapSkinControllerProvider).activeSkin.id,
        BuiltinMapSkins.obsidianGridId,
      );

      await controller.selectSkin('skin_invalida');
      final updated = container.read(activeMapSkinControllerProvider);
      expect(updated.activeSkin.id, BuiltinMapSkins.standardId);
      expect(updated.recoveredWithFallback, isTrue);
      expect(await store.loadSelectedSkinId(), BuiltinMapSkins.standardId);
    });

    test('AndroidSkinPersistenceStore persiste via MethodChannel e tolera ausência de plugin', () async {
      const channel = MethodChannel(AndroidSkinPersistenceStore.channelName);
      String? nativeStored;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'setActiveSkinId') {
          final args = call.arguments as Map<Object?, Object?>;
          nativeStored = args['skinId'] as String?;
          return null;
        }
        if (call.method == 'getActiveSkinId') {
          return nativeStored;
        }
        return null;
      });

      final store = AndroidSkinPersistenceStore(channel: channel);
      await store.saveSelectedSkinId(BuiltinMapSkins.slateHarborId);
      expect(await store.loadSelectedSkinId(), BuiltinMapSkins.slateHarborId);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      final fallbackStore = AndroidSkinPersistenceStore(channel: channel);
      expect(await fallbackStore.loadSelectedSkinId(), isNull);
    });
  });

  group('Map Skins — Galeria Visual e Acesso na Interface Principal', () {
    testWidgets('galeria exibe Estilos Base e Open World Collection', (
      WidgetTester tester,
    ) async {
      final store = InMemorySkinPersistenceStore();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            skinPersistenceStoreProvider.overrideWithValue(store),
          ],
          child: const MaterialApp(
            home: MapSkinsGalleryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Personalização do Mapa'), findsOneWidget);
      expect(find.text('Estilos Base'), findsOneWidget);
      expect(find.text('Open World Collection'), findsOneWidget);
      expect(find.text('Skin ativa: Standard'), findsOneWidget);

      for (final String name in const <String>[
        'Standard',
        'Urban Neon',
        'Retro Synthwave',
        'Cyber City',
        'Sunset Causeway',
        'Slate Harbor',
        'Obsidian Grid',
        'Azure Keys',
        'Frontier Ledger',
        'Phosphor Wastes',
        'Midnight Drift',
        'Amber Pursuit',
      ]) {
        await tester.scrollUntilVisible(find.text(name), 300);
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('Verde Basin'), findsNothing);

      await tester.tap(find.text('Azure Keys'));
      await tester.pumpAndSettle();

      expect(find.text('Skin "Azure Keys" selecionada.'), findsOneWidget);
      expect(await store.loadSelectedSkinId(), BuiltinMapSkins.azureKeysId);
    });

    testWidgets('acessível pelo botão de paleta da barra principal do aplicativo', (
      WidgetTester tester,
    ) async {
      final store = InMemorySkinPersistenceStore();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            skinPersistenceStoreProvider.overrideWithValue(store),
          ],
          child: const AtlasNavApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Personalização do Mapa'), findsOneWidget);
      expect(find.byType(MapSkinPreview), findsWidgets);
      expect(find.byType(MapSkinEmblem), findsWidgets);
    });
  });
}
