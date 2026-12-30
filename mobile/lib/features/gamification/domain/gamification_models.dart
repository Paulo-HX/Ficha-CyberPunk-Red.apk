import 'package:equatable/equatable.dart';

import '../../map_skins/data/builtin_map_skins.dart';

enum SkinRarity {
  common('Comum', 0xFF64748B, 52),
  rare('Rara', 0xFF2563EB, 28),
  epic('Épica', 0xFF9333EA, 14),
  legendary('Lendária', 0xFFD97706, 6);

  const SkinRarity(this.label, this.colorHex, this.baseWeight);
  final String label;
  final int colorHex;
  final int baseWeight;
}

enum AchievementCategory {
  fidelity('Fidelidade & Uso'),
  time('Tempo de Navegação'),
  distance('Distância'),
  routes('Variedade de Percursos'),
  places('Locais Visitados'),
  skinCollector('Colecionador de Estilos'),
  voiceJourney('Vozes da Jornada'),
  combinations('Combinações'),
  special('Especiais & Secretas');

  const AchievementCategory(this.label);
  final String label;
}

enum SpinTier { standard, special, premium }

enum SubscriptionPlanId { free, monthlyDemo, annualDemo }

enum SkinAccessReason { free, owned, weeklyFree, premiumDemo, locked }

enum VoiceAccessReason { free, owned, premiumDemo, locked }

enum DesignDirection {
  explorer('explorer', 'Direção A — Open World Explorer'),
  premium('premium', 'Direção B — Premium Gaming'),
  collection('collection', 'Direção C — Adventure Collection');

  const DesignDirection(this.id, this.label);
  final String id;
  final String label;
}

enum ExplorationPlaceCategory {
  restaurante('Restaurantes', 'food'),
  cafeteria('Cafeterias', 'cafe'),
  parque('Parques', 'outdoors'),
  praca('Praças', 'outdoors'),
  museu('Museus', 'culture'),
  monumento('Monumentos', 'culture'),
  pontoTuristico('Pontos turísticos', 'leisure'),
  shopping('Shopping centers', 'commerce'),
  praia('Praias', 'outdoors'),
  mirante('Mirantes', 'outdoors'),
  estadio('Estádios', 'leisure'),
  cinema('Cinemas', 'leisure'),
  localHistorico('Locais históricos', 'culture'),
  natureza('Natureza', 'outdoors'),
  comercio('Estabelecimentos comerciais', 'commerce');

  const ExplorationPlaceCategory(this.label, this.group);
  final String label;
  final String group;
}

enum AchievementMetricKey {
  activeDays,
  streakDays,
  navMinutes,
  distanceKm,
  completedTrips,
  distinctDestinations,
  distinctNeighborhoods,
  distinctCities,
  distinctStates,
  longTripsCount,
  alternativeRoutesCount,
  safeReturnsCount,
  visitedPlacesTotal,
  visitedCategoriesCount,
  visitedRestaurants,
  visitedCafes,
  visitedOutdoors,
  visitedCulture,
  unlockedSkinsCount,
  unlockedAchievementsCount,
  firstAdventureFlag,
  weekendActivityFlag,
  weeklySkinChosenFlag,
  skinsUsedInNavCount,
  maxTripsSingleSkin,
  maxMinutesSingleSkin,
  maxTripsSameSkinCollection,
  voicesUsedInNavCount,
  maxTripsSingleVoice,
  maxMinutesSingleVoice,
  voiceLanguagesUsedCount,
  voiceCategoriesUsedCount,
  combosUsedCount,
  maxTripsSingleCombo,
  urbanHarmonyFlag,
  retroComboFlag,
  futureComboFlag,
  crossThemeComboFlag,
  contrastComboFlag,
}

class AchievementRewardSpec extends Equatable {
  const AchievementRewardSpec({
    required this.xp,
    this.spinTier,
    this.skinId,
    this.voiceId,
    this.badgeId,
  });

  final int xp;
  final SpinTier? spinTier;
  final String? skinId;
  final String? voiceId;
  final String? badgeId;

  @override
  List<Object?> get props => <Object?>[xp, spinTier, skinId, voiceId, badgeId];
}

class AchievementDefinition extends Equatable {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.target,
    required this.unitLabel,
    required this.metricKey,
    required this.reward,
    this.secret = false,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final int target;
  final String unitLabel;
  final AchievementMetricKey metricKey;
  final AchievementRewardSpec reward;
  final bool secret;

  @override
  List<Object?> get props =>
      <Object?>[id, title, category, target, metricKey, reward, secret];
}

class StoreSkinCatalogItem extends Equatable {
  const StoreSkinCatalogItem({
    required this.skinId,
    required this.rarity,
    required this.demoPriceBrl,
    required this.isAlwaysFree,
    required this.isPremiumExclusive,
    required this.rouletteEligible,
    required this.rouletteWeight,
    required this.weeklyPoolEligible,
    this.collectionTag = 'Estilos Base',
  });

  final String skinId;
  final SkinRarity rarity;
  final double demoPriceBrl;
  final bool isAlwaysFree;
  final bool isPremiumExclusive;
  final bool rouletteEligible;
  final int rouletteWeight;
  final bool weeklyPoolEligible;
  final String collectionTag;

  String get formattedPrice => isAlwaysFree
      ? 'Gratuita'
      : 'R\$ ${demoPriceBrl.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  List<Object?> get props => <Object?>[
        skinId,
        rarity,
        demoPriceBrl,
        isAlwaysFree,
        isPremiumExclusive,
        rouletteEligible,
        rouletteWeight,
        weeklyPoolEligible,
        collectionTag,
      ];
}

class SpinTokenRecord extends Equatable {
  const SpinTokenRecord({
    required this.id,
    required this.tier,
    required this.sourceLabel,
    required this.earnedAtMs,
    this.consumedAtMs,
    this.rewardSkinId,
    this.fallbackXp,
  });

  final String id;
  final SpinTier tier;
  final String sourceLabel;
  final int earnedAtMs;
  final int? consumedAtMs;
  final String? rewardSkinId;
  final int? fallbackXp;

  bool get isConsumed => consumedAtMs != null;

  SpinTokenRecord copyWith({
    int? consumedAtMs,
    String? rewardSkinId,
    int? fallbackXp,
  }) {
    return SpinTokenRecord(
      id: id,
      tier: tier,
      sourceLabel: sourceLabel,
      earnedAtMs: earnedAtMs,
      consumedAtMs: consumedAtMs ?? this.consumedAtMs,
      rewardSkinId: rewardSkinId ?? this.rewardSkinId,
      fallbackXp: fallbackXp ?? this.fallbackXp,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'tier': tier.name,
        'sourceLabel': sourceLabel,
        'earnedAtMs': earnedAtMs,
        'consumedAtMs': consumedAtMs,
        'rewardSkinId': rewardSkinId,
        'fallbackXp': fallbackXp,
      };

  factory SpinTokenRecord.fromJson(Map<String, dynamic> json) {
    return SpinTokenRecord(
      id: json['id'] as String? ?? 'spn-0',
      tier: SpinTier.values.firstWhere(
        (t) => t.name == json['tier'],
        orElse: () => SpinTier.standard,
      ),
      sourceLabel: json['sourceLabel'] as String? ?? 'Marco',
      earnedAtMs: (json['earnedAtMs'] as num?)?.toInt() ?? 0,
      consumedAtMs: (json['consumedAtMs'] as num?)?.toInt(),
      rewardSkinId: json['rewardSkinId'] as String?,
      fallbackXp: (json['fallbackXp'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        tier,
        sourceLabel,
        earnedAtMs,
        consumedAtMs,
        rewardSkinId,
        fallbackXp,
      ];
}

class VisitedPlaceCheckIn extends Equatable {
  const VisitedPlaceCheckIn({
    required this.id,
    required this.placeName,
    required this.category,
    required this.checkedInAtMs,
    required this.dateKey,
    this.address,
    this.placeId,
  });

  final String id;
  final String placeName;
  final ExplorationPlaceCategory category;
  final int checkedInAtMs;
  final String dateKey;
  final String? address;
  final String? placeId;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'placeName': placeName,
        'category': category.name,
        'checkedInAtMs': checkedInAtMs,
        'dateKey': dateKey,
        'address': address,
        'placeId': placeId,
      };

  factory VisitedPlaceCheckIn.fromJson(Map<String, dynamic> json) {
    return VisitedPlaceCheckIn(
      id: json['id'] as String? ?? 'vis-0',
      placeName: json['placeName'] as String? ?? 'Local',
      category: ExplorationPlaceCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => ExplorationPlaceCategory.restaurante,
      ),
      checkedInAtMs: (json['checkedInAtMs'] as num?)?.toInt() ?? 0,
      dateKey: json['dateKey'] as String? ?? '2026-01-01',
      address: json['address'] as String?,
      placeId: json['placeId'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[id, placeName, category, checkedInAtMs, dateKey];
}

class SkinUnlockHistoryEntry extends Equatable {
  const SkinUnlockHistoryEntry({
    required this.id,
    required this.skinId,
    required this.source,
    required this.unlockedAtMs,
    required this.note,
  });

  final String id;
  final String skinId;
  final String source;
  final int unlockedAtMs;
  final String note;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'skinId': skinId,
        'source': source,
        'unlockedAtMs': unlockedAtMs,
        'note': note,
      };

  factory SkinUnlockHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SkinUnlockHistoryEntry(
      id: json['id'] as String? ?? 'skn-0',
      skinId: json['skinId'] as String? ?? BuiltinMapSkins.standardId,
      source: json['source'] as String? ?? 'free_default',
      unlockedAtMs: (json['unlockedAtMs'] as num?)?.toInt() ?? 0,
      note: json['note'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => <Object?>[id, skinId, source, unlockedAtMs, note];
}

class VoiceUnlockHistoryEntry extends Equatable {
  const VoiceUnlockHistoryEntry({
    required this.id,
    required this.voiceId,
    required this.source,
    required this.unlockedAtMs,
    required this.note,
  });

  final String id;
  final String voiceId;
  final String source;
  final int unlockedAtMs;
  final String note;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'voiceId': voiceId,
        'source': source,
        'unlockedAtMs': unlockedAtMs,
        'note': note,
      };

  factory VoiceUnlockHistoryEntry.fromJson(Map<String, dynamic> json) {
    return VoiceUnlockHistoryEntry(
      id: json['id'] as String? ?? 'voc-0',
      voiceId: json['voiceId'] as String? ?? 'voz-classica',
      source: json['source'] as String? ?? 'free_default',
      unlockedAtMs: (json['unlockedAtMs'] as num?)?.toInt() ?? 0,
      note: json['note'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => <Object?>[id, voiceId, source, unlockedAtMs, note];
}

class StyleUsageCounter extends Equatable {
  const StyleUsageCounter({
    required this.tripsCount,
    required this.effectiveSeconds,
    required this.lastUsedAtMs,
  });

  final int tripsCount;
  final int effectiveSeconds;
  final int lastUsedAtMs;

  StyleUsageCounter copyWith({
    int? tripsCount,
    int? effectiveSeconds,
    int? lastUsedAtMs,
  }) {
    return StyleUsageCounter(
      tripsCount: tripsCount ?? this.tripsCount,
      effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
      lastUsedAtMs: lastUsedAtMs ?? this.lastUsedAtMs,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'tripsCount': tripsCount,
        'effectiveSeconds': effectiveSeconds,
        'lastUsedAtMs': lastUsedAtMs,
      };

  factory StyleUsageCounter.fromJson(Map<String, dynamic> json) {
    return StyleUsageCounter(
      tripsCount: (json['tripsCount'] as num?)?.toInt() ?? 0,
      effectiveSeconds: (json['effectiveSeconds'] as num?)?.toInt() ?? 0,
      lastUsedAtMs: (json['lastUsedAtMs'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => <Object?>[tripsCount, effectiveSeconds, lastUsedAtMs];
}

/// Registro local de combinações usadas em navegação real.
/// Por privacidade e foco em leveza, NÃO armazena coordenadas GPS.
class ComboUsageRecord extends Equatable {
  const ComboUsageRecord({
    required this.comboKey,
    required this.skinId,
    required this.voiceId,
    required this.usedAtMs,
    required this.tripIds,
    required this.effectiveDurationSec,
    required this.tripsCount,
    required this.relatedAchievements,
  });

  final String comboKey;
  final String skinId;
  final String voiceId;
  final int usedAtMs;
  final List<String> tripIds;
  final int effectiveDurationSec;
  final int tripsCount;
  final List<String> relatedAchievements;

  ComboUsageRecord copyWith({
    int? usedAtMs,
    List<String>? tripIds,
    int? effectiveDurationSec,
    int? tripsCount,
    List<String>? relatedAchievements,
  }) {
    return ComboUsageRecord(
      comboKey: comboKey,
      skinId: skinId,
      voiceId: voiceId,
      usedAtMs: usedAtMs ?? this.usedAtMs,
      tripIds: tripIds ?? this.tripIds,
      effectiveDurationSec: effectiveDurationSec ?? this.effectiveDurationSec,
      tripsCount: tripsCount ?? this.tripsCount,
      relatedAchievements: relatedAchievements ?? this.relatedAchievements,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'comboKey': comboKey,
        'skinId': skinId,
        'voiceId': voiceId,
        'usedAtMs': usedAtMs,
        'tripIds': tripIds,
        'effectiveDurationSec': effectiveDurationSec,
        'tripsCount': tripsCount,
        'relatedAchievements': relatedAchievements,
      };

  factory ComboUsageRecord.fromJson(Map<String, dynamic> json) {
    return ComboUsageRecord(
      comboKey: json['comboKey'] as String? ?? 'standard::voz-classica',
      skinId: json['skinId'] as String? ?? BuiltinMapSkins.standardId,
      voiceId: json['voiceId'] as String? ?? 'voz-classica',
      usedAtMs: (json['usedAtMs'] as num?)?.toInt() ?? 0,
      tripIds: (json['tripIds'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      effectiveDurationSec:
          (json['effectiveDurationSec'] as num?)?.toInt() ?? 0,
      tripsCount: (json['tripsCount'] as num?)?.toInt() ?? 0,
      relatedAchievements:
          (json['relatedAchievements'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        comboKey,
        skinId,
        voiceId,
        usedAtMs,
        tripIds,
        effectiveDurationSec,
        tripsCount,
        relatedAchievements,
      ];
}

class ActivityLogEntry extends Equatable {
  const ActivityLogEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.detail,
    required this.xpDelta,
    required this.timestampMs,
  });

  final String id;
  final String type;
  final String title;
  final String detail;
  final int xpDelta;
  final int timestampMs;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'type': type,
        'title': title,
        'detail': detail,
        'xpDelta': xpDelta,
        'timestampMs': timestampMs,
      };

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) {
    return ActivityLogEntry(
      id: json['id'] as String? ?? 'act-0',
      type: json['type'] as String? ?? 'system',
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      xpDelta: (json['xpDelta'] as num?)?.toInt() ?? 0,
      timestampMs: (json['timestampMs'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[id, type, title, detail, xpDelta, timestampMs];
}

class WeeklySkinState extends Equatable {
  const WeeklySkinState({
    required this.hasChosenInitial,
    this.activeWeeklySkinId,
    this.startedAtMs,
    this.expiresAtMs,
    this.previousWeeklySkinId,
    this.rotationDurationDays = 7,
  });

  final bool hasChosenInitial;
  final String? activeWeeklySkinId;
  final int? startedAtMs;
  final int? expiresAtMs;
  final String? previousWeeklySkinId;
  final int rotationDurationDays;

  WeeklySkinState copyWith({
    bool? hasChosenInitial,
    String? activeWeeklySkinId,
    int? startedAtMs,
    int? expiresAtMs,
    String? previousWeeklySkinId,
    int? rotationDurationDays,
  }) {
    return WeeklySkinState(
      hasChosenInitial: hasChosenInitial ?? this.hasChosenInitial,
      activeWeeklySkinId: activeWeeklySkinId ?? this.activeWeeklySkinId,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      expiresAtMs: expiresAtMs ?? this.expiresAtMs,
      previousWeeklySkinId: previousWeeklySkinId ?? this.previousWeeklySkinId,
      rotationDurationDays: rotationDurationDays ?? this.rotationDurationDays,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'hasChosenInitial': hasChosenInitial,
        'activeWeeklySkinId': activeWeeklySkinId,
        'startedAtMs': startedAtMs,
        'expiresAtMs': expiresAtMs,
        'previousWeeklySkinId': previousWeeklySkinId,
        'rotationDurationDays': rotationDurationDays,
      };

  factory WeeklySkinState.fromJson(Map<String, dynamic> json) {
    return WeeklySkinState(
      hasChosenInitial: json['hasChosenInitial'] as bool? ?? false,
      activeWeeklySkinId: json['activeWeeklySkinId'] as String?,
      startedAtMs: (json['startedAtMs'] as num?)?.toInt(),
      expiresAtMs: (json['expiresAtMs'] as num?)?.toInt(),
      previousWeeklySkinId: json['previousWeeklySkinId'] as String?,
      rotationDurationDays:
          (json['rotationDurationDays'] as num?)?.toInt() ?? 7,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        hasChosenInitial,
        activeWeeklySkinId,
        startedAtMs,
        expiresAtMs,
        previousWeeklySkinId,
        rotationDurationDays,
      ];
}

class DemoSubscriptionState extends Equatable {
  const DemoSubscriptionState({
    required this.planId,
    required this.isActiveDemo,
    this.activatedAtMs,
  });

  final SubscriptionPlanId planId;
  final bool isActiveDemo;
  final int? activatedAtMs;

  Map<String, Object?> toJson() => <String, Object?>{
        'planId': planId.name,
        'isActiveDemo': isActiveDemo,
        'activatedAtMs': activatedAtMs,
      };

  factory DemoSubscriptionState.fromJson(Map<String, dynamic> json) {
    return DemoSubscriptionState(
      planId: SubscriptionPlanId.values.firstWhere(
        (p) => p.name == json['planId'],
        orElse: () => SubscriptionPlanId.free,
      ),
      isActiveDemo: json['isActiveDemo'] as bool? ?? false,
      activatedAtMs: (json['activatedAtMs'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => <Object?>[planId, isActiveDemo, activatedAtMs];
}

class GamificationProfileState extends Equatable {
  const GamificationProfileState({
    required this.localUserId,
    required this.nickname,
    this.designDirection = DesignDirection.premium,
    required this.xp,
    required this.activeDaysCount,
    required this.activeDayKeys,
    required this.currentStreak,
    required this.longestStreak,
    required this.streakFreezeAvailable,
    this.lastActiveDateKey,
    required this.totalDistanceKm,
    required this.totalNavSeconds,
    required this.completedTrips,
    required this.distinctDestinations,
    required this.distinctNeighborhoods,
    required this.distinctCities,
    required this.distinctStates,
    required this.longTripsCount,
    required this.alternativeRoutesCount,
    required this.safeReturnsCount,
    required this.weeklySkinChosen,
    required this.weekendExplorerCompleted,
    required this.dailyTripXpDateKey,
    required this.dailyTripXpEarned,
    required this.dailyCheckinDateKey,
    required this.dailyCheckinsCount,
    required this.lastTripCompletedAtMs,
    required this.unlockedAchievementIds,
    required this.unlockedBadgeIds,
    required this.unlockedSkinIds,
    this.unlockedVoiceIds = const <String>[
      'voz-classica',
      'voz-explorador-atlas',
      'voz-minimal-direta',
      'voz-pacific-horizon',
    ],
    required this.skinUnlockHistory,
    this.voiceUnlockHistory = const <VoiceUnlockHistoryEntry>[],
    this.skinUsageStats = const <String, StyleUsageCounter>{},
    this.voiceUsageStats = const <String, StyleUsageCounter>{},
    this.comboUsageRecords = const <ComboUsageRecord>[],
    required this.spinTokens,
    required this.consumedSpinIds,
    required this.claimedEventIds,
    required this.visitedPlaces,
    required this.activityHistory,
    required this.weeklySkin,
    required this.subscription,
  });

  final String localUserId;
  final String nickname;
  final DesignDirection designDirection;
  final int xp;
  final int activeDaysCount;
  final List<String> activeDayKeys;
  final int currentStreak;
  final int longestStreak;
  final int streakFreezeAvailable;
  final String? lastActiveDateKey;
  final double totalDistanceKm;
  final int totalNavSeconds;
  final int completedTrips;
  final List<String> distinctDestinations;
  final List<String> distinctNeighborhoods;
  final List<String> distinctCities;
  final List<String> distinctStates;
  final int longTripsCount;
  final int alternativeRoutesCount;
  final int safeReturnsCount;
  final bool weeklySkinChosen;
  final bool weekendExplorerCompleted;
  final String dailyTripXpDateKey;
  final int dailyTripXpEarned;
  final String dailyCheckinDateKey;
  final int dailyCheckinsCount;
  final int lastTripCompletedAtMs;
  final List<String> unlockedAchievementIds;
  final List<String> unlockedBadgeIds;
  final List<String> unlockedSkinIds;
  final List<String> unlockedVoiceIds;
  final List<SkinUnlockHistoryEntry> skinUnlockHistory;
  final List<VoiceUnlockHistoryEntry> voiceUnlockHistory;
  final Map<String, StyleUsageCounter> skinUsageStats;
  final Map<String, StyleUsageCounter> voiceUsageStats;
  final List<ComboUsageRecord> comboUsageRecords;
  final List<SpinTokenRecord> spinTokens;
  final List<String> consumedSpinIds;
  final List<String> claimedEventIds;
  final List<VisitedPlaceCheckIn> visitedPlaces;
  final List<ActivityLogEntry> activityHistory;
  final WeeklySkinState weeklySkin;
  final DemoSubscriptionState subscription;

  GamificationProfileState copyWith({
    String? localUserId,
    String? nickname,
    DesignDirection? designDirection,
    int? xp,
    int? activeDaysCount,
    List<String>? activeDayKeys,
    int? currentStreak,
    int? longestStreak,
    int? streakFreezeAvailable,
    String? lastActiveDateKey,
    double? totalDistanceKm,
    int? totalNavSeconds,
    int? completedTrips,
    List<String>? distinctDestinations,
    List<String>? distinctNeighborhoods,
    List<String>? distinctCities,
    List<String>? distinctStates,
    int? longTripsCount,
    int? alternativeRoutesCount,
    int? safeReturnsCount,
    bool? weeklySkinChosen,
    bool? weekendExplorerCompleted,
    String? dailyTripXpDateKey,
    int? dailyTripXpEarned,
    String? dailyCheckinDateKey,
    int? dailyCheckinsCount,
    int? lastTripCompletedAtMs,
    List<String>? unlockedAchievementIds,
    List<String>? unlockedBadgeIds,
    List<String>? unlockedSkinIds,
    List<String>? unlockedVoiceIds,
    List<SkinUnlockHistoryEntry>? skinUnlockHistory,
    List<VoiceUnlockHistoryEntry>? voiceUnlockHistory,
    Map<String, StyleUsageCounter>? skinUsageStats,
    Map<String, StyleUsageCounter>? voiceUsageStats,
    List<ComboUsageRecord>? comboUsageRecords,
    List<SpinTokenRecord>? spinTokens,
    List<String>? consumedSpinIds,
    List<String>? claimedEventIds,
    List<VisitedPlaceCheckIn>? visitedPlaces,
    List<ActivityLogEntry>? activityHistory,
    WeeklySkinState? weeklySkin,
    DemoSubscriptionState? subscription,
  }) {
    return GamificationProfileState(
      localUserId: localUserId ?? this.localUserId,
      nickname: nickname ?? this.nickname,
      designDirection: designDirection ?? this.designDirection,
      xp: xp ?? this.xp,
      activeDaysCount: activeDaysCount ?? this.activeDaysCount,
      activeDayKeys: activeDayKeys ?? this.activeDayKeys,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      streakFreezeAvailable:
          streakFreezeAvailable ?? this.streakFreezeAvailable,
      lastActiveDateKey: lastActiveDateKey ?? this.lastActiveDateKey,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      totalNavSeconds: totalNavSeconds ?? this.totalNavSeconds,
      completedTrips: completedTrips ?? this.completedTrips,
      distinctDestinations: distinctDestinations ?? this.distinctDestinations,
      distinctNeighborhoods:
          distinctNeighborhoods ?? this.distinctNeighborhoods,
      distinctCities: distinctCities ?? this.distinctCities,
      distinctStates: distinctStates ?? this.distinctStates,
      longTripsCount: longTripsCount ?? this.longTripsCount,
      alternativeRoutesCount:
          alternativeRoutesCount ?? this.alternativeRoutesCount,
      safeReturnsCount: safeReturnsCount ?? this.safeReturnsCount,
      weeklySkinChosen: weeklySkinChosen ?? this.weeklySkinChosen,
      weekendExplorerCompleted:
          weekendExplorerCompleted ?? this.weekendExplorerCompleted,
      dailyTripXpDateKey: dailyTripXpDateKey ?? this.dailyTripXpDateKey,
      dailyTripXpEarned: dailyTripXpEarned ?? this.dailyTripXpEarned,
      dailyCheckinDateKey: dailyCheckinDateKey ?? this.dailyCheckinDateKey,
      dailyCheckinsCount: dailyCheckinsCount ?? this.dailyCheckinsCount,
      lastTripCompletedAtMs:
          lastTripCompletedAtMs ?? this.lastTripCompletedAtMs,
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
      unlockedBadgeIds: unlockedBadgeIds ?? this.unlockedBadgeIds,
      unlockedSkinIds: unlockedSkinIds ?? this.unlockedSkinIds,
      unlockedVoiceIds: unlockedVoiceIds ?? this.unlockedVoiceIds,
      skinUnlockHistory: skinUnlockHistory ?? this.skinUnlockHistory,
      voiceUnlockHistory: voiceUnlockHistory ?? this.voiceUnlockHistory,
      skinUsageStats: skinUsageStats ?? this.skinUsageStats,
      voiceUsageStats: voiceUsageStats ?? this.voiceUsageStats,
      comboUsageRecords: comboUsageRecords ?? this.comboUsageRecords,
      spinTokens: spinTokens ?? this.spinTokens,
      consumedSpinIds: consumedSpinIds ?? this.consumedSpinIds,
      claimedEventIds: claimedEventIds ?? this.claimedEventIds,
      visitedPlaces: visitedPlaces ?? this.visitedPlaces,
      activityHistory: activityHistory ?? this.activityHistory,
      weeklySkin: weeklySkin ?? this.weeklySkin,
      subscription: subscription ?? this.subscription,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'localUserId': localUserId,
        'nickname': nickname,
        'designDirection': designDirection.id,
        'xp': xp,
        'activeDaysCount': activeDaysCount,
        'activeDayKeys': activeDayKeys,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'streakFreezeAvailable': streakFreezeAvailable,
        'lastActiveDateKey': lastActiveDateKey,
        'totalDistanceKm': totalDistanceKm,
        'totalNavSeconds': totalNavSeconds,
        'completedTrips': completedTrips,
        'distinctDestinations': distinctDestinations,
        'distinctNeighborhoods': distinctNeighborhoods,
        'distinctCities': distinctCities,
        'distinctStates': distinctStates,
        'longTripsCount': longTripsCount,
        'alternativeRoutesCount': alternativeRoutesCount,
        'safeReturnsCount': safeReturnsCount,
        'weeklySkinChosen': weeklySkinChosen,
        'weekendExplorerCompleted': weekendExplorerCompleted,
        'dailyTripXpDateKey': dailyTripXpDateKey,
        'dailyTripXpEarned': dailyTripXpEarned,
        'dailyCheckinDateKey': dailyCheckinDateKey,
        'dailyCheckinsCount': dailyCheckinsCount,
        'lastTripCompletedAtMs': lastTripCompletedAtMs,
        'unlockedAchievementIds': unlockedAchievementIds,
        'unlockedBadgeIds': unlockedBadgeIds,
        'unlockedSkinIds': unlockedSkinIds,
        'unlockedVoiceIds': unlockedVoiceIds,
        'skinUnlockHistory': skinUnlockHistory.map((e) => e.toJson()).toList(),
        'voiceUnlockHistory': voiceUnlockHistory.map((e) => e.toJson()).toList(),
        'skinUsageStats': skinUsageStats.map(
          (k, v) => MapEntry<String, Object?>(k, v.toJson()),
        ),
        'voiceUsageStats': voiceUsageStats.map(
          (k, v) => MapEntry<String, Object?>(k, v.toJson()),
        ),
        'comboUsageRecords':
            comboUsageRecords.map((e) => e.toJson()).toList(),
        'spinTokens': spinTokens.map((e) => e.toJson()).toList(),
        'consumedSpinIds': consumedSpinIds,
        'claimedEventIds': claimedEventIds,
        'visitedPlaces': visitedPlaces.map((e) => e.toJson()).toList(),
        'activityHistory': activityHistory.map((e) => e.toJson()).toList(),
        'weeklySkin': weeklySkin.toJson(),
        'subscription': subscription.toJson(),
      };

  static Map<String, StyleUsageCounter> _parseUsageMap(Object? raw) {
    if (raw is! Map) return const <String, StyleUsageCounter>{};
    final out = <String, StyleUsageCounter>{};
    for (final entry in raw.entries) {
      if (entry.key is String && entry.value is Map<String, dynamic>) {
        out[entry.key as String] =
            StyleUsageCounter.fromJson(entry.value as Map<String, dynamic>);
      }
    }
    return out;
  }

  factory GamificationProfileState.fromJson(Map<String, dynamic> json) {
    final dirId = json['designDirection'] as String?;
    return GamificationProfileState(
      localUserId: json['localUserId'] as String? ?? 'usr-local',
      nickname: json['nickname'] as String? ?? 'Explorador Local',
      designDirection: DesignDirection.values.firstWhere(
        (d) => d.id == dirId,
        orElse: () => DesignDirection.premium,
      ),
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      activeDaysCount: (json['activeDaysCount'] as num?)?.toInt() ?? 0,
      activeDayKeys: (json['activeDayKeys'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>(),
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      streakFreezeAvailable:
          (json['streakFreezeAvailable'] as num?)?.toInt() ?? 2,
      lastActiveDateKey: json['lastActiveDateKey'] as String?,
      totalDistanceKm: (json['totalDistanceKm'] as num?)?.toDouble() ?? 0.0,
      totalNavSeconds: (json['totalNavSeconds'] as num?)?.toInt() ?? 0,
      completedTrips: (json['completedTrips'] as num?)?.toInt() ?? 0,
      distinctDestinations:
          (json['distinctDestinations'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      distinctNeighborhoods:
          (json['distinctNeighborhoods'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      distinctCities:
          (json['distinctCities'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      distinctStates:
          (json['distinctStates'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      longTripsCount: (json['longTripsCount'] as num?)?.toInt() ?? 0,
      alternativeRoutesCount:
          (json['alternativeRoutesCount'] as num?)?.toInt() ?? 0,
      safeReturnsCount: (json['safeReturnsCount'] as num?)?.toInt() ?? 0,
      weeklySkinChosen: json['weeklySkinChosen'] as bool? ?? false,
      weekendExplorerCompleted:
          json['weekendExplorerCompleted'] as bool? ?? false,
      dailyTripXpDateKey: json['dailyTripXpDateKey'] as String? ?? '',
      dailyTripXpEarned: (json['dailyTripXpEarned'] as num?)?.toInt() ?? 0,
      dailyCheckinDateKey: json['dailyCheckinDateKey'] as String? ?? '',
      dailyCheckinsCount: (json['dailyCheckinsCount'] as num?)?.toInt() ?? 0,
      lastTripCompletedAtMs:
          (json['lastTripCompletedAtMs'] as num?)?.toInt() ?? 0,
      unlockedAchievementIds:
          (json['unlockedAchievementIds'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      unlockedBadgeIds:
          (json['unlockedBadgeIds'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      unlockedSkinIds:
          (json['unlockedSkinIds'] as List<dynamic>? ?? <dynamic>[BuiltinMapSkins.standardId])
              .cast<String>(),
      unlockedVoiceIds: (json['unlockedVoiceIds'] as List<dynamic>? ??
              <dynamic>[
                'voz-classica',
                'voz-explorador-atlas',
                'voz-minimal-direta',
                'voz-pacific-horizon',
              ])
          .cast<String>(),
      skinUnlockHistory:
          (json['skinUnlockHistory'] as List<dynamic>? ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(SkinUnlockHistoryEntry.fromJson)
              .toList(),
      voiceUnlockHistory:
          (json['voiceUnlockHistory'] as List<dynamic>? ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(VoiceUnlockHistoryEntry.fromJson)
              .toList(),
      skinUsageStats: _parseUsageMap(json['skinUsageStats']),
      voiceUsageStats: _parseUsageMap(json['voiceUsageStats']),
      comboUsageRecords:
          (json['comboUsageRecords'] as List<dynamic>? ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(ComboUsageRecord.fromJson)
              .toList(),
      spinTokens: (json['spinTokens'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SpinTokenRecord.fromJson)
          .toList(),
      consumedSpinIds:
          (json['consumedSpinIds'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      claimedEventIds:
          (json['claimedEventIds'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      visitedPlaces: (json['visitedPlaces'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(VisitedPlaceCheckIn.fromJson)
          .toList(),
      activityHistory:
          (json['activityHistory'] as List<dynamic>? ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(ActivityLogEntry.fromJson)
              .toList(),
      weeklySkin: json['weeklySkin'] is Map<String, dynamic>
          ? WeeklySkinState.fromJson(json['weeklySkin'] as Map<String, dynamic>)
          : const WeeklySkinState(hasChosenInitial: false),
      subscription: json['subscription'] is Map<String, dynamic>
          ? DemoSubscriptionState.fromJson(
              json['subscription'] as Map<String, dynamic>,
            )
          : const DemoSubscriptionState(
              planId: SubscriptionPlanId.free,
              isActiveDemo: false,
            ),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        localUserId,
        nickname,
        designDirection,
        xp,
        activeDaysCount,
        currentStreak,
        longestStreak,
        totalDistanceKm,
        totalNavSeconds,
        completedTrips,
        unlockedAchievementIds,
        unlockedBadgeIds,
        unlockedSkinIds,
        unlockedVoiceIds,
        skinUsageStats,
        voiceUsageStats,
        comboUsageRecords,
        spinTokens,
        consumedSpinIds,
        visitedPlaces,
        weeklySkin,
        subscription,
      ];
}
