import 'dart:math' as math;

import '../../map_skins/data/builtin_map_skins.dart';
import '../../voice/domain/voice_catalog.dart';
import 'gamification_catalog.dart';
import 'gamification_models.dart';

class LevelInfo {
  const LevelInfo({
    required this.level,
    required this.title,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.progressRatio,
    required this.xpRemaining,
  });

  final int level;
  final String title;
  final int currentLevelXp;
  final int nextLevelXp;
  final double progressRatio;
  final int xpRemaining;
}

class RouletteSpinOutcome {
  const RouletteSpinOutcome({
    required this.success,
    required this.tokenId,
    required this.rarity,
    required this.fallbackXpAwarded,
    required this.state,
    this.wonSkinId,
    this.error,
  });

  final bool success;
  final String tokenId;
  final SkinRarity rarity;
  final int fallbackXpAwarded;
  final GamificationProfileState state;
  final String? wonSkinId;
  final String? error;
}

class GamificationEngine {
  const GamificationEngine._();

  static const int maxDailyTripXp = 600;
  static const int maxTripXp = 180;
  static const int maxDailyCheckinXp = 8;
  static const int minTripMeters = 200;
  static const int minTripSeconds = 20;
  static const int minTripCooldownMs = 60000;
  static const double maxSpeedMps = 55.0;
  static const double maxSegmentJumpMeters = 1500.0;
  static const double minSegmentMeters = 8.0;
  static const double maxAccuracyMeters = 120.0;

  static String toLocalDateKey(int timestampMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  static int _diffDays(String olderKey, String newerKey) {
    final o = DateTime.tryParse(olderKey);
    final n = DateTime.tryParse(newerKey);
    if (o == null || n == null) return 999;
    return n.difference(o).inDays;
  }

  static double haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLng = (lng2 - lng1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static int levelThresholdXp(int level) {
    if (level <= 1) return 0;
    final n = level - 1;
    return n * 150 + n * (n - 1) * 45;
  }

  static LevelInfo calculateLevelInfo(int xp) {
    final safeXp = math.max(0, xp);
    var level = 1;
    while (level < 50 && safeXp >= levelThresholdXp(level + 1)) {
      level += 1;
    }
    final cur = levelThresholdXp(level);
    final next = levelThresholdXp(level + 1);
    final span = math.max(1, next - cur);
    final ratio = ((safeXp - cur) / span).clamp(0.0, 1.0);
    final idx = math.min(level - 1, GamificationCatalog.levelTitles.length - 1);
    return LevelInfo(
      level: level,
      title: GamificationCatalog.levelTitles[idx],
      currentLevelXp: cur,
      nextLevelXp: next,
      progressRatio: ratio,
      xpRemaining: math.max(0, next - safeXp),
    );
  }

  static GamificationProfileState createInitial({int? nowMs}) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final dateKey = toLocalDateKey(ts);
    final starterVoices =
        VoiceCatalog.all.where((v) => v.isStarterUnlocked).toList();
    return GamificationProfileState(
      localUserId: 'usr-${ts.toRadixString(36)}',
      nickname: 'Explorador Local',
      designDirection: DesignDirection.premium,
      xp: 0,
      activeDaysCount: 0,
      activeDayKeys: const <String>[],
      currentStreak: 0,
      longestStreak: 0,
      streakFreezeAvailable: 2,
      totalDistanceKm: 0,
      totalNavSeconds: 0,
      completedTrips: 0,
      distinctDestinations: const <String>[],
      distinctNeighborhoods: const <String>[],
      distinctCities: const <String>[],
      distinctStates: const <String>[],
      longTripsCount: 0,
      alternativeRoutesCount: 0,
      safeReturnsCount: 0,
      weeklySkinChosen: false,
      weekendExplorerCompleted: false,
      dailyTripXpDateKey: dateKey,
      dailyTripXpEarned: 0,
      dailyCheckinDateKey: dateKey,
      dailyCheckinsCount: 0,
      lastTripCompletedAtMs: 0,
      unlockedAchievementIds: const <String>[],
      unlockedBadgeIds: const <String>[],
      unlockedSkinIds: const <String>[BuiltinMapSkins.standardId],
      unlockedVoiceIds: starterVoices.map((v) => v.id).toList(),
      skinUnlockHistory: <SkinUnlockHistoryEntry>[
        SkinUnlockHistoryEntry(
          id: 'unlock-standard-default',
          skinId: BuiltinMapSkins.standardId,
          source: 'free_default',
          unlockedAtMs: ts,
          note: 'Skin padrão gratuita incluída em todas as contas.',
        ),
      ],
      voiceUnlockHistory: starterVoices
          .map(
            (v) => VoiceUnlockHistoryEntry(
              id: 'unlock-voice-${v.id}-default',
              voiceId: v.id,
              source: v.isAlwaysFree ? 'free_default' : 'starter_gift',
              unlockedAtMs: ts,
              note: v.isAlwaysFree
                  ? 'Voz gratuita incluída em todas as contas.'
                  : 'Voz inicial liberada gratuitamente para combinações.',
            ),
          )
          .toList(),
      skinUsageStats: const <String, StyleUsageCounter>{},
      voiceUsageStats: const <String, StyleUsageCounter>{},
      comboUsageRecords: const <ComboUsageRecord>[],
      spinTokens: const <SpinTokenRecord>[],
      consumedSpinIds: const <String>[],
      claimedEventIds: const <String>[],
      visitedPlaces: const <VisitedPlaceCheckIn>[],
      activityHistory: const <ActivityLogEntry>[],
      weeklySkin: const WeeklySkinState(hasChosenInitial: false),
      subscription: const DemoSubscriptionState(
        planId: SubscriptionPlanId.free,
        isActiveDemo: false,
      ),
    );
  }

  static String buildComboKey(String skinId, String voiceId) =>
      '$skinId::$voiceId';

  static num metricValue(
    GamificationProfileState state,
    AchievementMetricKey key,
  ) {
    switch (key) {
      case AchievementMetricKey.activeDays:
        return state.activeDaysCount;
      case AchievementMetricKey.streakDays:
        return math.max(state.currentStreak, state.longestStreak);
      case AchievementMetricKey.navMinutes:
        return state.totalNavSeconds ~/ 60;
      case AchievementMetricKey.distanceKm:
        return (state.totalDistanceKm * 10).floor() / 10.0;
      case AchievementMetricKey.completedTrips:
        return state.completedTrips;
      case AchievementMetricKey.distinctDestinations:
        return state.distinctDestinations.length;
      case AchievementMetricKey.distinctNeighborhoods:
        return state.distinctNeighborhoods.length;
      case AchievementMetricKey.distinctCities:
        return state.distinctCities.length;
      case AchievementMetricKey.distinctStates:
        return state.distinctStates.length;
      case AchievementMetricKey.longTripsCount:
        return state.longTripsCount;
      case AchievementMetricKey.alternativeRoutesCount:
        return state.alternativeRoutesCount;
      case AchievementMetricKey.safeReturnsCount:
        return state.safeReturnsCount;
      case AchievementMetricKey.visitedPlacesTotal:
        return state.visitedPlaces.length;
      case AchievementMetricKey.visitedCategoriesCount:
        return state.visitedPlaces.map((e) => e.category).toSet().length;
      case AchievementMetricKey.visitedRestaurants:
        return state.visitedPlaces
            .where((e) => e.category == ExplorationPlaceCategory.restaurante)
            .length;
      case AchievementMetricKey.visitedCafes:
        return state.visitedPlaces
            .where((e) => e.category == ExplorationPlaceCategory.cafeteria)
            .length;
      case AchievementMetricKey.visitedOutdoors:
        return state.visitedPlaces
            .where((e) => e.category.group == 'outdoors')
            .length;
      case AchievementMetricKey.visitedCulture:
        return state.visitedPlaces
            .where((e) => e.category.group == 'culture')
            .length;
      case AchievementMetricKey.unlockedSkinsCount:
        return state.unlockedSkinIds.length;
      case AchievementMetricKey.unlockedAchievementsCount:
        return state.unlockedAchievementIds.length;
      case AchievementMetricKey.firstAdventureFlag:
        return (state.completedTrips >= 1 && state.visitedPlaces.isNotEmpty)
            ? 1
            : 0;
      case AchievementMetricKey.weekendActivityFlag:
        return state.weekendExplorerCompleted ? 1 : 0;
      case AchievementMetricKey.weeklySkinChosenFlag:
        return state.weeklySkinChosen ? 1 : 0;
      case AchievementMetricKey.skinsUsedInNavCount:
        return state.skinUsageStats.values
            .where((u) => u.tripsCount > 0 || u.effectiveSeconds >= 60)
            .length;
      case AchievementMetricKey.maxTripsSingleSkin:
        var maxSkinTrips = 0;
        for (final u in state.skinUsageStats.values) {
          if (u.tripsCount > maxSkinTrips) maxSkinTrips = u.tripsCount;
        }
        return maxSkinTrips;
      case AchievementMetricKey.maxMinutesSingleSkin:
        var maxSkinSec = 0;
        for (final u in state.skinUsageStats.values) {
          if (u.effectiveSeconds > maxSkinSec) maxSkinSec = u.effectiveSeconds;
        }
        return maxSkinSec ~/ 60;
      case AchievementMetricKey.maxTripsSameSkinCollection:
        final byCollection = <String, int>{};
        for (final entry in state.skinUsageStats.entries) {
          if (entry.value.tripsCount <= 0) continue;
          final col =
              GamificationCatalog.storeItemFor(entry.key).collectionTag;
          byCollection[col] = (byCollection[col] ?? 0) + entry.value.tripsCount;
        }
        var bestColTrips = 0;
        for (final c in byCollection.values) {
          if (c > bestColTrips) bestColTrips = c;
        }
        return bestColTrips;
      case AchievementMetricKey.voicesUsedInNavCount:
        return state.voiceUsageStats.values
            .where((u) => u.tripsCount > 0 || u.effectiveSeconds >= 60)
            .length;
      case AchievementMetricKey.maxTripsSingleVoice:
        var maxVoiceTrips = 0;
        for (final u in state.voiceUsageStats.values) {
          if (u.tripsCount > maxVoiceTrips) maxVoiceTrips = u.tripsCount;
        }
        return maxVoiceTrips;
      case AchievementMetricKey.maxMinutesSingleVoice:
        var maxVoiceSec = 0;
        for (final u in state.voiceUsageStats.values) {
          if (u.effectiveSeconds > maxVoiceSec) maxVoiceSec = u.effectiveSeconds;
        }
        return maxVoiceSec ~/ 60;
      case AchievementMetricKey.voiceLanguagesUsedCount:
        final langs = <String>{};
        for (final entry in state.voiceUsageStats.entries) {
          if (entry.value.tripsCount <= 0 && entry.value.effectiveSeconds < 60) {
            continue;
          }
          langs.add(VoiceCatalog.byId(entry.key).languageCode);
        }
        return langs.length;
      case AchievementMetricKey.voiceCategoriesUsedCount:
        final cats = <VoiceCategory>{};
        for (final entry in state.voiceUsageStats.entries) {
          if (entry.value.tripsCount <= 0 && entry.value.effectiveSeconds < 60) {
            continue;
          }
          cats.add(VoiceCatalog.byId(entry.key).category);
        }
        return cats.length;
      case AchievementMetricKey.combosUsedCount:
        return state.comboUsageRecords
            .where((r) => r.tripsCount > 0 || r.effectiveDurationSec >= 60)
            .length;
      case AchievementMetricKey.maxTripsSingleCombo:
        var maxComboTrips = 0;
        for (final r in state.comboUsageRecords) {
          if (r.tripsCount > maxComboTrips) maxComboTrips = r.tripsCount;
        }
        return maxComboTrips;
      case AchievementMetricKey.urbanHarmonyFlag:
        return state.comboUsageRecords.any(
          (r) =>
              r.tripsCount >= 1 &&
              VoiceCatalog.resolveSkinThematicCluster(r.skinId) == 'urban' &&
              VoiceCatalog.byId(r.voiceId).category == VoiceCategory.urban,
        )
            ? 1
            : 0;
      case AchievementMetricKey.retroComboFlag:
        return state.comboUsageRecords.any(
          (r) =>
              r.tripsCount >= 1 &&
              VoiceCatalog.resolveSkinThematicCluster(r.skinId) == 'retro' &&
              VoiceCatalog.byId(r.voiceId).category == VoiceCategory.retro,
        )
            ? 1
            : 0;
      case AchievementMetricKey.futureComboFlag:
        return state.comboUsageRecords.any(
          (r) =>
              r.tripsCount >= 1 &&
              VoiceCatalog.resolveSkinThematicCluster(r.skinId) == 'futuristic' &&
              VoiceCatalog.byId(r.voiceId).category == VoiceCategory.futuristic,
        )
            ? 1
            : 0;
      case AchievementMetricKey.crossThemeComboFlag:
        return state.comboUsageRecords.any(
          (r) =>
              r.tripsCount >= 1 &&
              VoiceCatalog.resolveSkinThematicCluster(r.skinId) !=
                  VoiceCatalog.byId(r.voiceId).thematicCluster,
        )
            ? 1
            : 0;
      case AchievementMetricKey.contrastComboFlag:
        return state.comboUsageRecords.any((r) {
          if (r.tripsCount < 1 || r.skinId == BuiltinMapSkins.standardId) {
            return false;
          }
          final cat = VoiceCatalog.byId(r.voiceId).category;
          return cat == VoiceCategory.classic ||
              cat == VoiceCategory.minimalist;
        })
            ? 1
            : 0;
    }
  }

  static GamificationProfileState evaluateAchievements(
    GamificationProfileState initial, {
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    var next = initial;
    var changed = true;
    var passes = 0;

    while (changed && passes < 4) {
      changed = false;
      passes += 1;

      for (final ach in GamificationCatalog.achievements) {
        if (next.unlockedAchievementIds.contains(ach.id)) continue;
        final val = metricValue(next, ach.metricKey);
        if (val < ach.target) continue;

        final eventKey = 'ach:${ach.id}';
        if (next.claimedEventIds.contains(eventKey)) continue;

        changed = true;
        final updatedClaimed = <String>[...next.claimedEventIds, eventKey];
        final updatedAchievements = <String>[
          ...next.unlockedAchievementIds,
          ach.id,
        ];
        final updatedBadges = List<String>.from(next.unlockedBadgeIds);
        if (ach.reward.badgeId != null &&
            !updatedBadges.contains(ach.reward.badgeId)) {
          updatedBadges.add(ach.reward.badgeId!);
        }

        var updatedSkins = List<String>.from(next.unlockedSkinIds);
        var updatedSkinHist =
            List<SkinUnlockHistoryEntry>.from(next.skinUnlockHistory);
        var updatedVoices = List<String>.from(next.unlockedVoiceIds);
        var updatedVoiceHist =
            List<VoiceUnlockHistoryEntry>.from(next.voiceUnlockHistory);
        var updatedSpins = List<SpinTokenRecord>.from(next.spinTokens);
        var bonusXp = 0;

        if (ach.reward.skinId != null) {
          if (!updatedSkins.contains(ach.reward.skinId)) {
            updatedSkins.add(ach.reward.skinId!);
            updatedSkinHist.insert(
              0,
              SkinUnlockHistoryEntry(
                id: 'skn-$ts-${ach.id}',
                skinId: ach.reward.skinId!,
                source: ach.id == 'fid_first_contact'
                    ? 'welcome_reward'
                    : 'achievement',
                unlockedAtMs: ts,
                note: 'Desbloqueada pela conquista "${ach.title}"',
              ),
            );
          } else {
            final altKey = 'alt-spin:${ach.id}';
            if (!updatedClaimed.contains(altKey)) {
              updatedClaimed.add(altKey);
              updatedSpins.insert(
                0,
                SpinTokenRecord(
                  id: 'spn-alt-$ts-${ach.id}',
                  tier: SpinTier.special,
                  sourceLabel: 'Alternativa da conquista "${ach.title}"',
                  earnedAtMs: ts,
                ),
              );
            }
          }
        }

        if (ach.reward.voiceId != null) {
          if (!updatedVoices.contains(ach.reward.voiceId)) {
            updatedVoices.add(ach.reward.voiceId!);
            updatedVoiceHist.insert(
              0,
              VoiceUnlockHistoryEntry(
                id: 'voc-$ts-${ach.id}',
                voiceId: ach.reward.voiceId!,
                source: 'achievement',
                unlockedAtMs: ts,
                note: 'Desbloqueada pela conquista "${ach.title}"',
              ),
            );
          } else {
            bonusXp += 25;
          }
        }

        if (ach.reward.spinTier != null) {
          final spinKey = 'ach-spin:${ach.id}';
          if (!updatedClaimed.contains(spinKey)) {
            updatedClaimed.add(spinKey);
            updatedSpins.insert(
              0,
              SpinTokenRecord(
                id: 'spn-$ts-${ach.id}',
                tier: ach.reward.spinTier!,
                sourceLabel: 'Conquista: ${ach.title}',
                earnedAtMs: ts,
              ),
            );
          }
        }

        final updatedHistory = <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-$ts-${ach.id}',
            type: 'achievement',
            title: 'Conquista: ${ach.title}',
            detail: ach.description,
            xpDelta: ach.reward.xp + bonusXp,
            timestampMs: ts,
          ),
          ...next.activityHistory,
        ].take(120).toList();

        next = next.copyWith(
          xp: next.xp + ach.reward.xp + bonusXp,
          unlockedAchievementIds: updatedAchievements,
          unlockedBadgeIds: updatedBadges,
          unlockedSkinIds: updatedSkins,
          unlockedVoiceIds: updatedVoices,
          skinUnlockHistory: updatedSkinHist,
          voiceUnlockHistory: updatedVoiceHist,
          spinTokens: updatedSpins,
          claimedEventIds: updatedClaimed,
          activityHistory: updatedHistory,
        );
      }
    }

    return next;
  }

  static GamificationProfileState registerDailyAccess(
    GamificationProfileState state, {
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final dateKey = toLocalDateKey(ts);
    if (state.lastActiveDateKey == dateKey) {
      return evaluateAchievements(state, nowMs: ts);
    }

    var nextStreak = 1;
    var freezes = state.streakFreezeAvailable;
    final history = List<ActivityLogEntry>.from(state.activityHistory);

    if (state.lastActiveDateKey != null) {
      final gap = _diffDays(state.lastActiveDateKey!, dateKey);
      if (gap == 1) {
        nextStreak = state.currentStreak + 1;
      } else if (gap == 2 && freezes > 0) {
        freezes -= 1;
        nextStreak = state.currentStreak + 1;
        history.insert(
          0,
          ActivityLogEntry(
            id: 'act-freeze-$ts',
            type: 'streak',
            title: 'Pausa segura ativada',
            detail: 'Sequência de $nextStreak dias preservada sem penalidade.',
            xpDelta: 0,
            timestampMs: ts,
          ),
        );
      } else if (gap <= 0) {
        nextStreak = state.currentStreak;
      } else {
        nextStreak = 1;
      }
    }

    if (nextStreak > 0 && nextStreak % 7 == 0 && freezes < 2) {
      freezes += 1;
    }

    final daySet = state.activeDayKeys.toSet();
    final isNewDay = daySet.add(dateKey);

    return evaluateAchievements(
      state.copyWith(
        activeDaysCount:
            isNewDay ? state.activeDaysCount + 1 : state.activeDaysCount,
        activeDayKeys: daySet.toList(),
        currentStreak: nextStreak,
        longestStreak: math.max(state.longestStreak, nextStreak),
        streakFreezeAvailable: freezes,
        lastActiveDateKey: dateKey,
        activityHistory: history.take(120).toList(),
      ),
      nowMs: ts,
    );
  }

  static GamificationProfileState recordActiveNavigationSegment(
    GamificationProfileState state, {
    required double? prevLat,
    required double? prevLng,
    required double? nextLat,
    required double? nextLng,
    required int deltaSeconds,
    required double? accuracyMeters,
    required bool isForeground,
    required bool isActiveNavigation,
    String? activeSkinId,
    String? activeVoiceId,
    int? nowMs,
  }) {
    if (!isForeground || !isActiveNavigation) return state;
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final safeSeconds = deltaSeconds.clamp(0, 15);
    var addedMeters = 0.0;

    if (prevLat != null &&
        prevLng != null &&
        nextLat != null &&
        nextLng != null &&
        (accuracyMeters == null || accuracyMeters <= maxAccuracyMeters)) {
      final d = haversineMeters(prevLat, prevLng, nextLat, nextLng);
      final dt = math.max(1, safeSeconds);
      if (d >= minSegmentMeters &&
          d <= maxSegmentJumpMeters &&
          (d / dt) <= maxSpeedMps) {
        addedMeters = d;
      }
    }

    if (safeSeconds == 0 && addedMeters == 0) return state;
    final weekday = DateTime.fromMillisecondsSinceEpoch(ts).weekday;
    final isWeekend =
        weekday == DateTime.saturday || weekday == DateTime.sunday;

    var nextSkinUsage = state.skinUsageStats;
    if (activeSkinId != null && safeSeconds > 0) {
      nextSkinUsage = Map<String, StyleUsageCounter>.from(state.skinUsageStats);
      final prev = nextSkinUsage[activeSkinId] ??
          StyleUsageCounter(
            tripsCount: 0,
            effectiveSeconds: 0,
            lastUsedAtMs: ts,
          );
      nextSkinUsage[activeSkinId] = prev.copyWith(
        effectiveSeconds: prev.effectiveSeconds + safeSeconds,
        lastUsedAtMs: ts,
      );
    }

    var nextVoiceUsage = state.voiceUsageStats;
    if (activeVoiceId != null && safeSeconds > 0) {
      final resolvedVoiceId = VoiceCatalog.byId(activeVoiceId).id;
      nextVoiceUsage =
          Map<String, StyleUsageCounter>.from(state.voiceUsageStats);
      final prev = nextVoiceUsage[resolvedVoiceId] ??
          StyleUsageCounter(
            tripsCount: 0,
            effectiveSeconds: 0,
            lastUsedAtMs: ts,
          );
      nextVoiceUsage[resolvedVoiceId] = prev.copyWith(
        effectiveSeconds: prev.effectiveSeconds + safeSeconds,
        lastUsedAtMs: ts,
      );
    }

    var nextCombos = state.comboUsageRecords;
    if (activeSkinId != null && activeVoiceId != null && safeSeconds > 0) {
      final resolvedVoiceId = VoiceCatalog.byId(activeVoiceId).id;
      final comboKey = buildComboKey(activeSkinId, resolvedVoiceId);
      final idx = nextCombos.indexWhere((c) => c.comboKey == comboKey);
      nextCombos = List<ComboUsageRecord>.from(state.comboUsageRecords);
      if (idx >= 0) {
        final cur = nextCombos[idx];
        nextCombos[idx] = cur.copyWith(
          usedAtMs: ts,
          effectiveDurationSec: cur.effectiveDurationSec + safeSeconds,
        );
      } else {
        nextCombos.insert(
          0,
          ComboUsageRecord(
            comboKey: comboKey,
            skinId: activeSkinId,
            voiceId: resolvedVoiceId,
            usedAtMs: ts,
            tripIds: const <String>[],
            effectiveDurationSec: safeSeconds,
            tripsCount: 0,
            relatedAchievements: const <String>[],
          ),
        );
        if (nextCombos.length > 60) {
          nextCombos = nextCombos.take(60).toList();
        }
      }
    }

    return evaluateAchievements(
      state.copyWith(
        totalNavSeconds: state.totalNavSeconds + safeSeconds,
        totalDistanceKm:
            ((state.totalDistanceKm + addedMeters / 1000.0) * 1000).round() /
                1000.0,
        weekendExplorerCompleted: state.weekendExplorerCompleted || isWeekend,
        skinUsageStats: nextSkinUsage,
        voiceUsageStats: nextVoiceUsage,
        comboUsageRecords: nextCombos,
      ),
      nowMs: ts,
    );
  }

  static GamificationProfileState recordTripCompletion(
    GamificationProfileState state, {
    required String tripId,
    required double distanceMeters,
    required int durationSeconds,
    required String destinationName,
    String? neighborhood,
    String? city,
    String? stateName,
    bool usedAlternativeRoute = false,
    bool returnedToSavedBase = false,
    String? activeSkinId,
    String? activeVoiceId,
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final eventKey = 'trip:$tripId';
    if (state.claimedEventIds.contains(eventKey)) return state;
    if (distanceMeters < minTripMeters || durationSeconds < minTripSeconds) {
      return state;
    }
    if (state.lastTripCompletedAtMs > 0 &&
        (ts - state.lastTripCompletedAtMs).abs() < minTripCooldownMs) {
      return state;
    }

    final dateKey = toLocalDateKey(ts);
    final usedToday =
        state.dailyTripXpDateKey == dateKey ? state.dailyTripXpEarned : 0;
    final remainingCap = math.max(0, maxDailyTripXp - usedToday);
    final km = distanceMeters / 1000.0;
    final rawXp = (25 + math.min(km * 4, 155)).round();
    final grantedXp = math.min(maxTripXp, math.min(rawXp, remainingCap));

    List<String> addUnique(List<String> src, String? val) {
      final clean = val?.trim();
      if (clean == null || clean.isEmpty) return src;
      if (src.any((s) => s.toLowerCase() == clean.toLowerCase())) return src;
      return <String>[...src, clean];
    }

    final weekday = DateTime.fromMillisecondsSinceEpoch(ts).weekday;
    final isWeekend =
        weekday == DateTime.saturday || weekday == DateTime.sunday;

    final skinUsed = activeSkinId ?? BuiltinMapSkins.standardId;
    final voiceUsed = VoiceCatalog.byId(activeVoiceId).id;
    final comboKey = buildComboKey(skinUsed, voiceUsed);

    final nextSkinUsage =
        Map<String, StyleUsageCounter>.from(state.skinUsageStats);
    final prevSkin = nextSkinUsage[skinUsed] ??
        StyleUsageCounter(
          tripsCount: 0,
          effectiveSeconds: 0,
          lastUsedAtMs: ts,
        );
    nextSkinUsage[skinUsed] = prevSkin.copyWith(
      tripsCount: prevSkin.tripsCount + 1,
      effectiveSeconds: math.max(prevSkin.effectiveSeconds, durationSeconds),
      lastUsedAtMs: ts,
    );

    final nextVoiceUsage =
        Map<String, StyleUsageCounter>.from(state.voiceUsageStats);
    final prevVoice = nextVoiceUsage[voiceUsed] ??
        StyleUsageCounter(
          tripsCount: 0,
          effectiveSeconds: 0,
          lastUsedAtMs: ts,
        );
    nextVoiceUsage[voiceUsed] = prevVoice.copyWith(
      tripsCount: prevVoice.tripsCount + 1,
      effectiveSeconds: math.max(prevVoice.effectiveSeconds, durationSeconds),
      lastUsedAtMs: ts,
    );

    var nextCombos = List<ComboUsageRecord>.from(state.comboUsageRecords);
    final existingComboIdx =
        nextCombos.indexWhere((c) => c.comboKey == comboKey);
    if (existingComboIdx >= 0) {
      final cur = nextCombos[existingComboIdx];
      final updatedTripIds = cur.tripIds.contains(tripId)
          ? cur.tripIds
          : <String>[tripId, ...cur.tripIds].take(30).toList();
      nextCombos[existingComboIdx] = cur.copyWith(
        usedAtMs: ts,
        tripIds: updatedTripIds,
        tripsCount: cur.tripsCount + 1,
        effectiveDurationSec: cur.effectiveDurationSec > 0
            ? cur.effectiveDurationSec
            : durationSeconds,
      );
    } else {
      nextCombos.insert(
        0,
        ComboUsageRecord(
          comboKey: comboKey,
          skinId: skinUsed,
          voiceId: voiceUsed,
          usedAtMs: ts,
          tripIds: <String>[tripId],
          effectiveDurationSec: durationSeconds,
          tripsCount: 1,
          relatedAchievements: const <String>[],
        ),
      );
      if (nextCombos.length > 60) {
        nextCombos = nextCombos.take(60).toList();
      }
    }

    final prevUnlocked = state.unlockedAchievementIds.toSet();

    final evaluated = evaluateAchievements(
      state.copyWith(
        xp: state.xp + grantedXp,
        dailyTripXpDateKey: dateKey,
        dailyTripXpEarned: usedToday + grantedXp,
        lastTripCompletedAtMs: ts,
        claimedEventIds: <String>[...state.claimedEventIds, eventKey],
        completedTrips: state.completedTrips + 1,
        distinctDestinations:
            addUnique(state.distinctDestinations, destinationName),
        distinctNeighborhoods:
            addUnique(state.distinctNeighborhoods, neighborhood),
        distinctCities: addUnique(state.distinctCities, city),
        distinctStates: addUnique(state.distinctStates, stateName),
        longTripsCount: state.longTripsCount + (km >= 15 ? 1 : 0),
        alternativeRoutesCount:
            state.alternativeRoutesCount + (usedAlternativeRoute ? 1 : 0),
        safeReturnsCount:
            state.safeReturnsCount + (returnedToSavedBase ? 1 : 0),
        weekendExplorerCompleted: state.weekendExplorerCompleted || isWeekend,
        skinUsageStats: nextSkinUsage,
        voiceUsageStats: nextVoiceUsage,
        comboUsageRecords: nextCombos,
        activityHistory: <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-trp-$ts',
            type: 'trip',
            title: 'Viagem concluída: $destinationName',
            detail: '${km.toStringAsFixed(1)} km validados',
            xpDelta: grantedXp,
            timestampMs: ts,
          ),
          ...state.activityHistory,
        ].take(120).toList(),
      ),
      nowMs: ts,
    );

    final newlyUnlocked = evaluated.unlockedAchievementIds
        .where((id) => !prevUnlocked.contains(id))
        .toList();
    if (newlyUnlocked.isEmpty) return evaluated;

    return evaluated.copyWith(
      comboUsageRecords: evaluated.comboUsageRecords.map((rec) {
        if (rec.comboKey != comboKey) return rec;
        return rec.copyWith(
          relatedAchievements: <String>{
            ...rec.relatedAchievements,
            ...newlyUnlocked,
          }.toList(),
        );
      }).toList(),
    );
  }

  static ({GamificationProfileState state, bool accepted, String message})
      checkInVisitedPlace(
    GamificationProfileState state, {
    required String placeName,
    required ExplorationPlaceCategory category,
    String? address,
    String? placeId,
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final dateKey = toLocalDateKey(ts);
    final sig = (placeId ?? placeName.trim().toLowerCase());
    final dedupeKey = 'checkin:$dateKey:$sig:${category.name}';
    if (state.claimedEventIds.contains(dedupeKey)) {
      return (
        state: state,
        accepted: false,
        message: 'Check-in já registrado neste local hoje.',
      );
    }

    final sameDayCount =
        state.dailyCheckinDateKey == dateKey ? state.dailyCheckinsCount : 0;
    final grantsXp = sameDayCount < maxDailyCheckinXp;
    final xpDelta = grantsXp ? 35 : 0;
    final weekday = DateTime.fromMillisecondsSinceEpoch(ts).weekday;
    final isWeekend =
        weekday == DateTime.saturday || weekday == DateTime.sunday;

    final next = evaluateAchievements(
      state.copyWith(
        xp: state.xp + xpDelta,
        dailyCheckinDateKey: dateKey,
        dailyCheckinsCount: sameDayCount + 1,
        claimedEventIds: <String>[...state.claimedEventIds, dedupeKey],
        visitedPlaces: <VisitedPlaceCheckIn>[
          VisitedPlaceCheckIn(
            id: 'vis-$ts',
            placeName: placeName.trim(),
            category: category,
            checkedInAtMs: ts,
            dateKey: dateKey,
            address: address,
            placeId: placeId,
          ),
          ...state.visitedPlaces,
        ],
        weekendExplorerCompleted: state.weekendExplorerCompleted || isWeekend,
        activityHistory: <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-chk-$ts',
            type: 'checkin',
            title: 'Check-in: ${placeName.trim()}',
            detail: category.label,
            xpDelta: xpDelta,
            timestampMs: ts,
          ),
          ...state.activityHistory,
        ].take(120).toList(),
      ),
      nowMs: ts,
    );

    return (
      state: next,
      accepted: true,
      message: grantsXp
          ? 'Check-in confirmado (+35 XP).'
          : 'Check-in confirmado (limite diário de XP atingido).',
    );
  }

  static GamificationProfileState chooseInitialWeeklySkin(
    GamificationProfileState state,
    String skinId, {
    int? nowMs,
  }) {
    if (!GamificationCatalog.weeklyEligibleSkinIds.contains(skinId)) {
      return state;
    }
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final durMs = state.weeklySkin.rotationDurationDays * 86400000;
    return evaluateAchievements(
      state.copyWith(
        weeklySkinChosen: true,
        weeklySkin: state.weeklySkin.copyWith(
          hasChosenInitial: true,
          activeWeeklySkinId: skinId,
          startedAtMs: ts,
          expiresAtMs: ts + durMs,
        ),
        activityHistory: <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-wk-$ts',
            type: 'weekly_skin',
            title: 'Skin da semana escolhida',
            detail: 'Skin $skinId ativada gratuitamente por 7 dias.',
            xpDelta: 0,
            timestampMs: ts,
          ),
          ...state.activityHistory,
        ].take(120).toList(),
      ),
      nowMs: ts,
    );
  }

  static ({GamificationProfileState state, bool rotated}) syncWeeklySkinRotation(
    GamificationProfileState state, {
    required bool isNavigating,
    int? nowMs,
    double Function()? rngFn,
  }) {
    if (isNavigating) return (state: state, rotated: false);
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final wk = state.weeklySkin;
    if (!wk.hasChosenInitial || wk.expiresAtMs == null || ts < wk.expiresAtMs!) {
      return (state: state, rotated: false);
    }

    final candidates = GamificationCatalog.weeklyEligibleSkinIds
        .where((id) => id != wk.activeWeeklySkinId)
        .toList();
    final pool =
        candidates.isEmpty ? GamificationCatalog.weeklyEligibleSkinIds : candidates;
    final rand = (rngFn ?? math.Random().nextDouble)().clamp(0.0, 0.9999);
    final nextId = pool[(rand * pool.length).floor()];
    final durMs = wk.rotationDurationDays * 86400000;

    return (
      state: state.copyWith(
        weeklySkin: wk.copyWith(
          previousWeeklySkinId: wk.activeWeeklySkinId,
          activeWeeklySkinId: nextId,
          startedAtMs: ts,
          expiresAtMs: ts + durMs,
        ),
        activityHistory: <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-wkrot-$ts',
            type: 'weekly_skin',
            title: 'Nova Skin da Semana disponível',
            detail: 'Rotação automática segura aplicada fora da navegação.',
            xpDelta: 0,
            timestampMs: ts,
          ),
          ...state.activityHistory,
        ].take(120).toList(),
      ),
      rotated: true,
    );
  }

  static ({bool allowed, SkinAccessReason reason}) skinAccess(
    GamificationProfileState state,
    String skinId,
  ) {
    final item = GamificationCatalog.storeItemFor(skinId);
    if (item.isAlwaysFree) {
      return (allowed: true, reason: SkinAccessReason.free);
    }
    if (state.unlockedSkinIds.contains(skinId)) {
      return (allowed: true, reason: SkinAccessReason.owned);
    }
    if (state.weeklySkin.activeWeeklySkinId == skinId) {
      return (allowed: true, reason: SkinAccessReason.weeklyFree);
    }
    if (state.subscription.isActiveDemo) {
      return (allowed: true, reason: SkinAccessReason.premiumDemo);
    }
    return (allowed: false, reason: SkinAccessReason.locked);
  }

  static RouletteSpinOutcome spinRoulette(
    GamificationProfileState state,
    String tokenId, {
    double Function()? rngFn,
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final tokenIndex = state.spinTokens.indexWhere((t) => t.id == tokenId);
    if (tokenIndex < 0) {
      return RouletteSpinOutcome(
        success: false,
        tokenId: tokenId,
        rarity: SkinRarity.common,
        fallbackXpAwarded: 0,
        state: state,
        error: 'Ficha não encontrada.',
      );
    }

    final token = state.spinTokens[tokenIndex];
    if (token.isConsumed || state.consumedSpinIds.contains(tokenId)) {
      return RouletteSpinOutcome(
        success: false,
        tokenId: tokenId,
        rarity: SkinRarity.common,
        fallbackXpAwarded: 0,
        state: state,
        error: 'Este giro já foi consumido.',
      );
    }

    final unownedPool = GamificationCatalog.storeSkins
        .where(
          (item) =>
              item.rouletteEligible &&
              !state.unlockedSkinIds.contains(item.skinId),
        )
        .toList();

    if (unownedPool.isEmpty) {
      final fallbackXp = token.tier == SpinTier.premium
          ? 280
          : token.tier == SpinTier.special
              ? 220
              : 180;
      final nextTokens = List<SpinTokenRecord>.from(state.spinTokens);
      nextTokens[tokenIndex] =
          token.copyWith(consumedAtMs: ts, fallbackXp: fallbackXp);
      final nextBadges = state.unlockedBadgeIds.contains('badge_full_collection')
          ? state.unlockedBadgeIds
          : <String>[...state.unlockedBadgeIds, 'badge_full_collection'];

      final updated = evaluateAchievements(
        state.copyWith(
          xp: state.xp + fallbackXp,
          spinTokens: nextTokens,
          consumedSpinIds: <String>[...state.consumedSpinIds, tokenId],
          unlockedBadgeIds: nextBadges,
        ),
        nowMs: ts,
      );

      return RouletteSpinOutcome(
        success: true,
        tokenId: tokenId,
        rarity: SkinRarity.legendary,
        fallbackXpAwarded: fallbackXp,
        state: updated,
      );
    }

    final rand = rngFn ?? math.Random().nextDouble;
    final picked =
        unownedPool[(rand().clamp(0.0, 0.9999) * unownedPool.length).floor()];
    final nextTokens = List<SpinTokenRecord>.from(state.spinTokens);
    nextTokens[tokenIndex] =
        token.copyWith(consumedAtMs: ts, rewardSkinId: picked.skinId);

    final updated = evaluateAchievements(
      state.copyWith(
        xp: state.xp + 25,
        spinTokens: nextTokens,
        consumedSpinIds: <String>[...state.consumedSpinIds, tokenId],
        unlockedSkinIds: <String>[...state.unlockedSkinIds, picked.skinId],
        skinUnlockHistory: <SkinUnlockHistoryEntry>[
          SkinUnlockHistoryEntry(
            id: 'skn-rou-$ts',
            skinId: picked.skinId,
            source: 'roulette',
            unlockedAtMs: ts,
            note: 'Roleta (${picked.rarity.label})',
          ),
          ...state.skinUnlockHistory,
        ],
      ),
      nowMs: ts,
    );

    return RouletteSpinOutcome(
      success: true,
      tokenId: tokenId,
      rarity: picked.rarity,
      fallbackXpAwarded: 0,
      wonSkinId: picked.skinId,
      state: updated,
    );
  }

  static GamificationProfileState purchaseSkinDemo(
    GamificationProfileState state,
    String skinId, {
    int? nowMs,
  }) {
    if (state.unlockedSkinIds.contains(skinId)) return state;
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final meta = GamificationCatalog.storeItemFor(skinId);
    return evaluateAchievements(
      state.copyWith(
        unlockedSkinIds: <String>[...state.unlockedSkinIds, skinId],
        skinUnlockHistory: <SkinUnlockHistoryEntry>[
          SkinUnlockHistoryEntry(
            id: 'skn-demo-$ts',
            skinId: skinId,
            source: 'demo_purchase',
            unlockedAtMs: ts,
            note: 'Compra demonstrativa (${meta.formattedPrice} · sem cobrança real)',
          ),
          ...state.skinUnlockHistory,
        ],
      ),
      nowMs: ts,
    );
  }

  static ({bool allowed, VoiceAccessReason reason}) voiceAccess(
    GamificationProfileState state,
    String voiceId,
  ) {
    final preset = VoiceCatalog.byId(voiceId);
    if (preset.isAlwaysFree) {
      return (allowed: true, reason: VoiceAccessReason.free);
    }
    if (state.unlockedVoiceIds.contains(preset.id)) {
      return (allowed: true, reason: VoiceAccessReason.owned);
    }
    if (state.subscription.isActiveDemo) {
      return (allowed: true, reason: VoiceAccessReason.premiumDemo);
    }
    return (allowed: false, reason: VoiceAccessReason.locked);
  }

  static GamificationProfileState purchaseVoiceDemo(
    GamificationProfileState state,
    String voiceId, {
    int? nowMs,
  }) {
    final preset = VoiceCatalog.byId(voiceId);
    if (state.unlockedVoiceIds.contains(preset.id)) return state;
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return evaluateAchievements(
      state.copyWith(
        unlockedVoiceIds: <String>[...state.unlockedVoiceIds, preset.id],
        voiceUnlockHistory: <VoiceUnlockHistoryEntry>[
          VoiceUnlockHistoryEntry(
            id: 'voc-demo-$ts',
            voiceId: preset.id,
            source: 'demo_purchase',
            unlockedAtMs: ts,
            note: 'Compra demonstrativa (${preset.formattedPrice} · sem cobrança real)',
          ),
          ...state.voiceUnlockHistory,
        ],
        activityHistory: <ActivityLogEntry>[
          ActivityLogEntry(
            id: 'act-voc-$ts',
            type: 'voice_demo',
            title: 'Voz adquirida (demo): ${preset.name}',
            detail: 'Simulação local sem cobrança real (${preset.formattedPrice}).',
            xpDelta: 0,
            timestampMs: ts,
          ),
          ...state.activityHistory,
        ].take(120).toList(),
      ),
      nowMs: ts,
    );
  }

  static GamificationProfileState setDesignDirection(
    GamificationProfileState state,
    DesignDirection direction,
  ) {
    return state.copyWith(designDirection: direction);
  }

  static GamificationProfileState activateDemoSubscription(
    GamificationProfileState state,
    SubscriptionPlanId planId, {
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final active = planId != SubscriptionPlanId.free;
    return state.copyWith(
      subscription: DemoSubscriptionState(
        planId: planId,
        isActiveDemo: active,
        activatedAtMs: active ? ts : null,
      ),
    );
  }
}
