import 'map_skin.dart';

/// Contrato de persistência local da escolha visual do usuário (desacoplado da UI).
abstract interface class SkinPersistenceStore {
  Future<String?> loadSelectedSkinId();
  Future<void> saveSelectedSkinId(String skinId);
}

/// Resultado do carregamento de skin com indicação de fallback automático.
class LoadedSkinResult {
  const LoadedSkinResult({
    required this.skin,
    required this.usedFallback,
  });

  final MapSkin skin;
  final bool usedFallback;
}

/// Repositório do catálogo local e seleção persistida de skins.
abstract interface class MapSkinRepository {
  List<MapSkin> getAllSkins();
  MapSkin getDefaultSkin();
  MapSkin? findById(String id);
  Future<LoadedSkinResult> loadSavedOrDefault();
  Future<void> saveSelection(String skinId);
}
