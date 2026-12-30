import 'package:flutter_test/flutter_test.dart';

import 'package:atlas_navigation/features/gamification/domain/gamification_engine.dart';
import 'package:atlas_navigation/features/gamification/domain/gamification_models.dart';
import 'package:atlas_navigation/features/map_skins/data/builtin_map_skins.dart';

void main() {
  group('GamificationEngine', () {
    test('awards welcome skin and XP on first daily access without duplication', () {
      final initial = GamificationEngine.createInitial(nowMs: 1700000000000);
      final day1 = GamificationEngine.registerDailyAccess(
        initial,
        nowMs: 1700000000000,
      );

      expect(day1.activeDaysCount, 1);
      expect(day1.unlockedAchievementIds, contains('fid_first_contact'));
      expect(day1.unlockedSkinIds, contains(BuiltinMapSkins.urbanNeonId));
      expect(day1.xp, 50);

      final repeatedSameDay = GamificationEngine.registerDailyAccess(
        day1,
        nowMs: 1700003600000,
      );
      expect(repeatedSameDay.activeDaysCount, 1);
      expect(repeatedSameDay.xp, 50);
    });

    test('preserves streak using safe pause shield when skipping 1 day', () {
      const day1Ms = 1704067200000; // 2024-01-01
      const day2Ms = day1Ms + 86400000;
      const day4Ms = day1Ms + 3 * 86400000;

      var state = GamificationEngine.createInitial(nowMs: day1Ms);
      state = GamificationEngine.registerDailyAccess(state, nowMs: day1Ms);
      state = GamificationEngine.registerDailyAccess(state, nowMs: day2Ms);
      expect(state.currentStreak, 2);

      state = GamificationEngine.registerDailyAccess(state, nowMs: day4Ms);
      expect(state.currentStreak, 3);
      expect(state.streakFreezeAvailable, 1);
    });

    test('rejects background ticks, unrealistic GPS teleports, and duplicate trips', () {
      var state = GamificationEngine.createInitial(nowMs: 1700000000000);

      // Background navigation ignored
      state = GamificationEngine.recordActiveNavigationSegment(
        state,
        prevLat: -23.55,
        prevLng: -46.63,
        nextLat: -23.552,
        nextLng: -46.63,
        deltaSeconds: 10,
        accuracyMeters: 10,
        isForeground: false,
        isActiveNavigation: true,
        nowMs: 1700000010000,
      );
      expect(state.totalNavSeconds, 0);
      expect(state.totalDistanceKm, 0);

      // Unrealistic 5km teleport in 2 seconds ignored
      state = GamificationEngine.recordActiveNavigationSegment(
        state,
        prevLat: -23.55,
        prevLng: -46.63,
        nextLat: -23.60,
        nextLng: -46.63,
        deltaSeconds: 2,
        accuracyMeters: 10,
        isForeground: true,
        isActiveNavigation: true,
        nowMs: 1700000012000,
      );
      expect(state.totalDistanceKm, 0);

      // Valid trip + duplicate trip id deduplication
      state = GamificationEngine.recordTripCompletion(
        state,
        tripId: 'trip-1',
        distanceMeters: 4200,
        durationSeconds: 600,
        destinationName: 'Museu de Arte',
        nowMs: 1700001000000,
      );
      final xpAfterFirst = state.xp;
      expect(state.completedTrips, 1);

      state = GamificationEngine.recordTripCompletion(
        state,
        tripId: 'trip-1',
        distanceMeters: 4200,
        durationSeconds: 600,
        destinationName: 'Museu de Arte',
        nowMs: 1700002000000,
      );
      expect(state.completedTrips, 1);
      expect(state.xp, xpAfterFirst);
    });

    test('roulette consumes spin token once and never rotates weekly skin during active nav', () {
      var state = GamificationEngine.createInitial(nowMs: 1700000000000);
      state = state.copyWith(
        spinTokens: const <SpinTokenRecord>[
          SpinTokenRecord(
            id: 'spn-test',
            tier: SpinTier.standard,
            sourceLabel: 'Teste',
            earnedAtMs: 1700000000000,
          ),
        ],
      );

      final firstSpin = GamificationEngine.spinRoulette(
        state,
        'spn-test',
        rngFn: () => 0.25,
        nowMs: 1700000010000,
      );
      expect(firstSpin.success, isTrue);
      expect(firstSpin.wonSkinId, isNotNull);

      final replaySpin = GamificationEngine.spinRoulette(
        firstSpin.state,
        'spn-test',
        rngFn: () => 0.25,
      );
      expect(replaySpin.success, isFalse);

      var wkState = GamificationEngine.chooseInitialWeeklySkin(
        firstSpin.state,
        BuiltinMapSkins.cyberCityId,
        nowMs: 1700000000000,
      );

      // Must NOT rotate during active navigation even after 10 days
      final duringNav = GamificationEngine.syncWeeklySkinRotation(
        wkState,
        isNavigating: true,
        nowMs: 1700000000000 + 10 * 86400000,
      );
      expect(duringNav.rotated, isFalse);
      expect(
        duringNav.state.weeklySkin.activeWeeklySkinId,
        BuiltinMapSkins.cyberCityId,
      );

      // Rotates cleanly once navigation is idle
      final whenIdle = GamificationEngine.syncWeeklySkinRotation(
        duringNav.state,
        isNavigating: false,
        nowMs: 1700000000000 + 10 * 86400000,
      );
      expect(whenIdle.rotated, isTrue);
      expect(
        whenIdle.state.weeklySkin.activeWeeklySkinId,
        isNot(BuiltinMapSkins.cyberCityId),
      );
    });

    test('tracks skin/voice/combo stats only via active nav or completed trips without GPS coordinates', () {
      var state = GamificationEngine.createInitial(nowMs: 1700000000000);

      // Starter voices should already be unlocked and free
      expect(
        state.unlockedVoiceIds,
        containsAll(<String>[
          'voz-classica',
          'voz-explorador-atlas',
          'voz-minimal-direta',
          'voz-pacific-horizon',
        ]),
      );
      expect(state.skinUsageStats, isEmpty);
      expect(state.voiceUsageStats, isEmpty);
      expect(state.comboUsageRecords, isEmpty);

      // Purchasing a voice in demo store unlocks it without touching navigation counters
      state = GamificationEngine.purchaseVoiceDemo(
        state,
        'voz-neon-riviera',
        nowMs: 1700000001000,
      );
      expect(state.unlockedVoiceIds, contains('voz-neon-riviera'));
      expect(state.comboUsageRecords, isEmpty);

      // Foreground inactive tick must NOT record voice/skin/combo stats
      state = GamificationEngine.recordActiveNavigationSegment(
        state,
        prevLat: -23.55,
        prevLng: -46.63,
        nextLat: -23.552,
        nextLng: -46.63,
        deltaSeconds: 10,
        accuracyMeters: 10,
        isForeground: true,
        isActiveNavigation: false,
        activeSkinId: BuiltinMapSkins.urbanNeonId,
        activeVoiceId: 'voz-classica',
        nowMs: 1700000010000,
      );
      expect(state.comboUsageRecords, isEmpty);

      // Trip 1: stylized skin + classical voice => unlocks Contrast Alchemy, Free Identity, My Identity
      state = GamificationEngine.recordTripCompletion(
        state,
        tripId: 'trip-combo-1',
        distanceMeters: 2500,
        durationSeconds: 320,
        destinationName: 'Parque Ibirapuera',
        activeSkinId: BuiltinMapSkins.retroSynthwaveId,
        activeVoiceId: 'voz-classica',
        nowMs: 1700001000000,
      );
      expect(state.comboUsageRecords.length, 1);
      final combo1 = state.comboUsageRecords.first;
      expect(combo1.comboKey, '${BuiltinMapSkins.retroSynthwaveId}::voz-classica');
      expect(combo1.tripsCount, 1);
      expect(
        state.unlockedAchievementIds,
        containsAll(<String>[
          'sty_first_impression',
          'voc_first_guidance',
          'cmb_my_identity',
          'cmb_free_identity',
          'cmb_contrast_alchemy',
        ]),
      );
      // Verify no GPS coordinate fields exist in serialized ComboUsageRecord
      final serializedCombo = combo1.toJson();
      expect(serializedCombo.containsKey('lat'), isFalse);
      expect(serializedCombo.containsKey('lng'), isFalse);

      // Trip 2: Portuguese European voice => unlocks Poliglota
      state = GamificationEngine.recordTripCompletion(
        state,
        tripId: 'trip-combo-2',
        distanceMeters: 2200,
        durationSeconds: 260,
        destinationName: 'Centro Cultural',
        activeSkinId: BuiltinMapSkins.urbanNeonId,
        activeVoiceId: 'voz-pacific-horizon',
        nowMs: 1700002000000,
      );
      expect(state.unlockedAchievementIds, contains('voc_polyglot'));
    });
  });
}
