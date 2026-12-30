import 'package:flutter/services.dart';

import '../domain/map_skin.dart';
import '../domain/map_skin_repository.dart';
import 'builtin_map_skins.dart';

/// Persistência local em memória (usada em testes ou fallback quando canal nativo não está disponível).
class InMemorySkinPersistenceStore implements SkinPersistenceStore {
  InMemorySkinPersistenceStore([this._storedId]);

  String? _storedId;

  @override
  Future<String?> loadSelectedSkinId() async => _storedId;

  @override
  Future<void> saveSelectedSkinId(String skinId) async {
    _storedId = skinId;
  }
}

/// Persistência local nativa Android via MethodChannel (SharedPreferences),
/// sem adicionar dependências externas e sem envolver serviços de GPS/rede.
class AndroidSkinPersistenceStore implements SkinPersistenceStore {
  AndroidSkinPersistenceStore({
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.atlasarcade.nav/skin_preferences';
  final MethodChannel _channel;
  String? _memoryFallback;

  @override
  Future<String?> loadSelectedSkinId() async {
    try {
      final value = await _channel.invokeMethod<String>('getActiveSkinId');
      return value ?? _memoryFallback;
    } on MissingPluginException {
      return _memoryFallback;
    } on PlatformException {
      return _memoryFallback;
    }
  }

  @override
  Future<void> saveSelectedSkinId(String skinId) async {
    _memoryFallback = skinId;
    try {
      await _channel.invokeMethod<void>('setActiveSkinId', <String, Object?>{
        'skinId': skinId,
      });
    } on MissingPluginException {
      // Ambiente sem plugin nativo (ex.: testes ou desktop) mantém fallback em memória.
    } on PlatformException {
      // Evita interromper a navegação ou seleção visual caso haja falha transitória de I/O.
    }
  }
}

class LocalMapSkinRepository implements MapSkinRepository {
  LocalMapSkinRepository({
    required SkinPersistenceStore persistenceStore,
    List<MapSkin>? catalog,
  })  : _persistenceStore = persistenceStore,
        _catalog = catalog ?? BuiltinMapSkins.all;

  final SkinPersistenceStore _persistenceStore;
  final List<MapSkin> _catalog;

  @override
  List<MapSkin> getAllSkins() => List<MapSkin>.unmodifiable(_catalog);

  @override
  MapSkin getDefaultSkin() {
    for (final skin in _catalog) {
      if (skin.isDefault) return skin;
    }
    return BuiltinMapSkins.standard;
  }

  @override
  MapSkin? findById(String id) {
    for (final skin in _catalog) {
      if (skin.id == id) return skin;
    }
    return null;
  }

  @override
  Future<LoadedSkinResult> loadSavedOrDefault() async {
    final savedId = await _persistenceStore.loadSelectedSkinId();
    if (savedId == null || savedId.trim().isEmpty) {
      return LoadedSkinResult(
        skin: getDefaultSkin(),
        usedFallback: false,
      );
    }

    final matched = findById(savedId);
    if (matched == null) {
      final fallback = getDefaultSkin();
      await _persistenceStore.saveSelectedSkinId(fallback.id);
      return LoadedSkinResult(
        skin: fallback,
        usedFallback: true,
      );
    }

    return LoadedSkinResult(
      skin: matched,
      usedFallback: false,
    );
  }

  @override
  Future<void> saveSelection(String skinId) async {
    final target = findById(skinId) ?? getDefaultSkin();
    await _persistenceStore.saveSelectedSkinId(target.id);
  }
}
