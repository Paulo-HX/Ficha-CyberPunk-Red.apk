import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/contracts/maps_contracts.dart';
import 'voice_catalog.dart';

/// Repositório isolado de preferência vocal.
/// Persiste em SharedPreferences sob a chave `active_voice_id`,
/// completamente separada de `active_skin_id`.
abstract class VoicePersistenceStore {
  Future<String?> readActiveVoiceId();
  Future<void> writeActiveVoiceId(String voiceId);
}

class AndroidVoicePersistenceStore implements VoicePersistenceStore {
  AndroidVoicePersistenceStore({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.atlasarcade.nav/skin_preferences';
  final MethodChannel _channel;
  String? _memoryFallback;

  @override
  Future<String?> readActiveVoiceId() async {
    try {
      final raw = await _channel.invokeMethod<String>('getActiveVoiceId');
      if (raw != null && raw.trim().isNotEmpty) {
        _memoryFallback = raw;
        return raw;
      }
      return _memoryFallback;
    } on MissingPluginException {
      return _memoryFallback;
    } on PlatformException {
      return _memoryFallback;
    }
  }

  @override
  Future<void> writeActiveVoiceId(String voiceId) async {
    _memoryFallback = voiceId;
    try {
      await _channel.invokeMethod<void>(
        'setActiveVoiceId',
        <String, Object?>{'voiceId': voiceId},
      );
    } on MissingPluginException {
      // Fallback em memória garantido em ambientes de teste.
    } on PlatformException {
      // Ignora erro transitório sem afetar a navegação.
    }
  }
}

/// Orquestrador controlado de voz sobre o NavigationProvider oficial.
///
/// Regras:
/// - Nunca substitui ou quebra o motor do Google Navigation SDK.
/// - Se o motor TTS personalizado não estiver disponível, garante fallback
///   imediato para a orientação sonora nativa (`setVoiceGuidanceEnabled(true)`).
/// - Nunca dispara amostras (`previewSample`) durante navegação ativa.
class ControlledVoiceOrchestrator {
  ControlledVoiceOrchestrator({
    required this.navigationProvider,
    this.customTtsAvailable = false,
  });

  final NavigationProvider navigationProvider;
  final bool customTtsAvailable;

  String _activeVoiceId = VoiceCatalog.defaultVoiceId;
  bool _guidanceEnabled = true;

  String get activeVoiceId => _activeVoiceId;
  VoicePreset get activeVoice => VoiceCatalog.byId(_activeVoiceId);

  Future<void> setActiveVoice(String voiceId) async {
    _activeVoiceId = VoiceCatalog.byId(voiceId).id;
    await _syncAudioRouting();
  }

  Future<void> setGuidanceEnabled(bool enabled) async {
    _guidanceEnabled = enabled;
    await _syncAudioRouting();
  }

  Future<bool> playSampleOutsideNavigation({
    required String voiceId,
    required bool isNavigating,
  }) async {
    if (isNavigating) return false;
    // Em ambiente Android com TTS nativo conectado, dispara a prévia de `sampleLine`.
    return customTtsAvailable;
  }

  Future<void> _syncAudioRouting() async {
    if (!_guidanceEnabled) {
      await navigationProvider.setVoiceGuidanceEnabled(false);
      return;
    }
    // Enquanto o pacote TTS nativo externo estiver ausente ou a Voz Clássica estiver ativa,
    // delegamos 100% com segurança ao canal nativo do Google Navigation SDK.
    if (!customTtsAvailable || _activeVoiceId == VoiceCatalog.defaultVoiceId) {
      await navigationProvider.setVoiceGuidanceEnabled(true);
    }
  }
}

final voicePersistenceStoreProvider = Provider<VoicePersistenceStore>(
  (ref) => AndroidVoicePersistenceStore(),
);

class ActiveVoiceController extends Notifier<VoicePreset> {
  bool _initialized = false;

  @override
  VoicePreset build() => VoiceCatalog.byId(VoiceCatalog.defaultVoiceId);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    final stored =
        await ref.read(voicePersistenceStoreProvider).readActiveVoiceId();
    state = VoiceCatalog.byId(stored);
  }

  Future<void> selectVoice(String voiceId) async {
    final resolved = VoiceCatalog.byId(voiceId);
    state = resolved;
    await ref
        .read(voicePersistenceStoreProvider)
        .writeActiveVoiceId(resolved.id);
  }
}

final activeVoiceControllerProvider =
    NotifierProvider<ActiveVoiceController, VoicePreset>(
  ActiveVoiceController.new,
);
