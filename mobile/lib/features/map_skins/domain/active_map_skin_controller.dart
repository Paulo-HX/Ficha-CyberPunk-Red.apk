import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../data/builtin_map_skins.dart';
import 'map_skin.dart';
import 'map_skin_repository.dart';

class MapSkinsState extends Equatable {
  const MapSkinsState({
    required this.availableSkins,
    required this.activeSkin,
    required this.previewBrightness,
    required this.isInitialized,
    required this.recoveredWithFallback,
    this.feedbackMessage,
  });

  const MapSkinsState.initial()
      : availableSkins = BuiltinMapSkins.all,
        activeSkin = BuiltinMapSkins.standard,
        previewBrightness = Brightness.dark,
        isInitialized = false,
        recoveredWithFallback = false,
        feedbackMessage = null;

  final List<MapSkin> availableSkins;
  final MapSkin activeSkin;
  final Brightness previewBrightness;
  final bool isInitialized;
  final bool recoveredWithFallback;
  final String? feedbackMessage;

  MapSkinsState copyWith({
    List<MapSkin>? availableSkins,
    MapSkin? activeSkin,
    Brightness? previewBrightness,
    bool? isInitialized,
    bool? recoveredWithFallback,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return MapSkinsState(
      availableSkins: availableSkins ?? this.availableSkins,
      activeSkin: activeSkin ?? this.activeSkin,
      previewBrightness: previewBrightness ?? this.previewBrightness,
      isInitialized: isInitialized ?? this.isInitialized,
      recoveredWithFallback:
          recoveredWithFallback ?? this.recoveredWithFallback,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        availableSkins,
        activeSkin,
        previewBrightness,
        isInitialized,
        recoveredWithFallback,
        feedbackMessage,
      ];
}

class ActiveMapSkinController extends Notifier<MapSkinsState> {
  @override
  MapSkinsState build() => const MapSkinsState.initial();

  Future<void> initialize() async {
    if (state.isInitialized) return;
    final MapSkinRepository repo = ref.read(mapSkinRepositoryProvider);
    final loaded = await repo.loadSavedOrDefault();
    state = state.copyWith(
      availableSkins: repo.getAllSkins(),
      activeSkin: loaded.skin,
      isInitialized: true,
      recoveredWithFallback: loaded.usedFallback,
      feedbackMessage: loaded.usedFallback
          ? 'Estilo salvo inválido; restaurado automaticamente para Standard.'
          : null,
    );
  }

  Future<void> selectSkin(String skinId) async {
    final MapSkinRepository repo = ref.read(mapSkinRepositoryProvider);
    final found = repo.findById(skinId);
    final bool fallbackTriggered = found == null;
    final MapSkin resolved = found ?? repo.getDefaultSkin();

    await repo.saveSelection(resolved.id);

    state = state.copyWith(
      activeSkin: resolved,
      isInitialized: true,
      recoveredWithFallback: fallbackTriggered,
      feedbackMessage: fallbackTriggered
          ? 'Skin "$skinId" não encontrada. Aplicado estilo padrão Standard.'
          : 'Skin "${resolved.name}" selecionada.',
    );
  }

  Future<void> restoreDefault() async {
    final MapSkinRepository repo = ref.read(mapSkinRepositoryProvider);
    final defaultSkin = repo.getDefaultSkin();
    await repo.saveSelection(defaultSkin.id);
    state = state.copyWith(
      activeSkin: defaultSkin,
      isInitialized: true,
      recoveredWithFallback: false,
      feedbackMessage: 'Visual padrão "${defaultSkin.name}" restaurado.',
    );
  }

  void setPreviewBrightness(Brightness brightness) {
    state = state.copyWith(
      previewBrightness: brightness,
      clearFeedback: true,
    );
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }
}

final activeMapSkinControllerProvider =
    NotifierProvider<ActiveMapSkinController, MapSkinsState>(
  ActiveMapSkinController.new,
);
