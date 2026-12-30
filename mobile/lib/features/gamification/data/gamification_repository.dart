import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../voice/domain/voice_catalog.dart';
import '../domain/gamification_engine.dart';
import '../domain/gamification_models.dart';

abstract class GamificationPersistenceStore {
  Future<GamificationProfileState?> load();
  Future<void> save(GamificationProfileState state);
}

class InMemoryGamificationStore implements GamificationPersistenceStore {
  GamificationProfileState? _cached;

  @override
  Future<GamificationProfileState?> load() async => _cached;

  @override
  Future<void> save(GamificationProfileState state) async {
    _cached = state;
  }
}

class AndroidGamificationPersistenceStore
    implements GamificationPersistenceStore {
  AndroidGamificationPersistenceStore({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.atlasarcade.nav/skin_preferences';
  final MethodChannel _channel;
  GamificationProfileState? _memoryFallback;

  @override
  Future<GamificationProfileState?> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('getGamificationState');
      if (raw == null || raw.trim().isEmpty) return _memoryFallback;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = GamificationProfileState.fromJson(decoded);
      _memoryFallback = parsed;
      return parsed;
    } on MissingPluginException {
      return _memoryFallback;
    } on PlatformException {
      return _memoryFallback;
    } on FormatException {
      return _memoryFallback;
    }
  }

  @override
  Future<void> save(GamificationProfileState state) async {
    _memoryFallback = state;
    try {
      await _channel.invokeMethod<void>(
        'setGamificationState',
        <String, Object?>{'payload': jsonEncode(state.toJson())},
      );
    } on MissingPluginException {
      // Ambiente sem canal nativo mantém fallback local em memória.
    } on PlatformException {
      // Falha transitória de I/O não interrompe o fluxo local.
    }
  }
}

final gamificationStoreProvider = Provider<GamificationPersistenceStore>(
  (ref) => AndroidGamificationPersistenceStore(),
);

class GamificationController extends Notifier<GamificationProfileState> {
  bool _initialized = false;

  @override
  GamificationProfileState build() => GamificationEngine.createInitial();

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    final store = ref.read(gamificationStoreProvider);
    final loaded = await store.load();
    var base = loaded ?? GamificationEngine.createInitial();
    final starterIds = VoiceCatalog.all
        .where((v) => v.isStarterUnlocked)
        .map((v) => v.id)
        .toList();
    final mergedVoices = <String>{...base.unlockedVoiceIds, ...starterIds}.toList();
    if (mergedVoices.length != base.unlockedVoiceIds.length) {
      base = base.copyWith(unlockedVoiceIds: mergedVoices);
    }
    final updated = GamificationEngine.registerDailyAccess(base);
    state = updated;
    await store.save(updated);
  }

  Future<void> _commit(GamificationProfileState next) async {
    state = next;
    await ref.read(gamificationStoreProvider).save(next);
  }

  Future<void> updateNickname(String nickname) async {
    final clean = nickname.trim();
    if (clean.isEmpty) return;
    await _commit(state.copyWith(nickname: clean));
  }

  Future<({bool accepted, String message})> checkInPlace({
    required String placeName,
    required ExplorationPlaceCategory category,
    String? address,
  }) async {
    final res = GamificationEngine.checkInVisitedPlace(
      state,
      placeName: placeName,
      category: category,
      address: address,
    );
    await _commit(res.state);
    return (accepted: res.accepted, message: res.message);
  }

  Future<void> chooseInitialWeeklySkin(String skinId) async {
    final next = GamificationEngine.chooseInitialWeeklySkin(state, skinId);
    await _commit(next);
  }

  Future<bool> syncWeeklyRotation({required bool isNavigating}) async {
    final res = GamificationEngine.syncWeeklySkinRotation(
      state,
      isNavigating: isNavigating,
    );
    if (res.rotated) {
      await _commit(res.state);
    }
    return res.rotated;
  }

  Future<RouletteSpinOutcome> spinRoulette(String tokenId) async {
    final outcome = GamificationEngine.spinRoulette(state, tokenId);
    if (outcome.success) {
      await _commit(outcome.state);
    }
    return outcome;
  }

  Future<void> purchaseSkinDemo(String skinId) async {
    final next = GamificationEngine.purchaseSkinDemo(state, skinId);
    await _commit(next);
  }

  Future<void> purchaseVoiceDemo(String voiceId) async {
    final next = GamificationEngine.purchaseVoiceDemo(state, voiceId);
    await _commit(next);
  }

  Future<void> setDesignDirection(DesignDirection direction) async {
    final next = GamificationEngine.setDesignDirection(state, direction);
    await _commit(next);
  }

  Future<void> activateDemoSubscription(SubscriptionPlanId planId) async {
    final next = GamificationEngine.activateDemoSubscription(state, planId);
    await _commit(next);
  }
}

final gamificationControllerProvider =
    NotifierProvider<GamificationController, GamificationProfileState>(
  GamificationController.new,
);
