import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../map_skins/data/builtin_map_skins.dart';
import '../../map_skins/domain/active_map_skin_controller.dart';
import '../../voice/domain/controlled_voice_orchestrator.dart';
import '../../voice/domain/voice_catalog.dart';
import '../data/gamification_repository.dart';
import '../domain/gamification_catalog.dart';
import '../domain/gamification_engine.dart';
import '../domain/gamification_models.dart';

class GamificationHubPage extends ConsumerStatefulWidget {
  const GamificationHubPage({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  @override
  ConsumerState<GamificationHubPage> createState() =>
      _GamificationHubPageState();
}

class _GamificationHubPageState extends ConsumerState<GamificationHubPage> {
  late int _tabIndex;
  final TextEditingController _placeController = TextEditingController();
  ExplorationPlaceCategory _selectedCategory =
      ExplorationPlaceCategory.restaurante;
  SubscriptionPlanId _chosenPlan = SubscriptionPlanId.annualDemo;
  int _subStep = 1;
  int _collectionSubTab = 0; // 0 = Conquistas, 1 = Combos, 2 = Roleta & Semana
  int _storeSubTab = 0; // 0 = Skins, 1 = Vozes, 2 = Planos Demo
  AchievementCategory? _achFilter;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex.clamp(0, 4);
    Future<void>.microtask(() {
      ref.read(gamificationControllerProvider.notifier).initialize();
      ref.read(activeMapSkinControllerProvider.notifier).initialize();
      ref.read(activeVoiceControllerProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _placeController.dispose();
    super.dispose();
  }

  Color _directionAccent(DesignDirection dir) {
    switch (dir) {
      case DesignDirection.explorer:
        return const Color(0xFFD97706);
      case DesignDirection.collection:
        return const Color(0xFFA855F7);
      case DesignDirection.premium:
        return const Color(0xFF06B6D4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gamificationControllerProvider);
    final controller = ref.read(gamificationControllerProvider.notifier);
    final activeSkin =
        ref.watch(activeMapSkinControllerProvider.select((s) => s.activeSkin));
    final activeVoice = ref.watch(activeVoiceControllerProvider);
    final level = GamificationEngine.calculateLevelInfo(state.xp);
    final pendingSpins =
        state.spinTokens.where((t) => !t.isConsumed).toList();
    final accent = _directionAccent(state.designDirection);

    final filteredAchievements = _achFilter == null
        ? GamificationCatalog.achievements
        : GamificationCatalog.achievements
            .where((a) => a.category == _achFilter)
            .toList();

    return DefaultTabController(
      length: 5,
      initialIndex: _tabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${state.nickname} · Nível ${level.level}'),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: accent,
            tabs: const <Widget>[
              Tab(text: 'Explorar'),
              Tab(text: 'Coleção'),
              Tab(text: 'Loja'),
              Tab(text: 'Experiência'),
              Tab(text: 'Perfil'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            // 0. Explorar (check-in estritamente voluntário)
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Diário de Exploração (${state.designDirection.label})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Check-in estritamente voluntário: nenhum local é registrado automaticamente por proximidade.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _placeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do local visitado',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ExplorationPlaceCategory>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoria (15 disponíveis)',
                    border: OutlineInputBorder(),
                  ),
                  items: ExplorationPlaceCategory.values
                      .map(
                        (c) => DropdownMenuItem<ExplorationPlaceCategory>(
                          value: c,
                          child: Text(c.label),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    final name = _placeController.text.trim();
                    if (name.isEmpty) return;
                    final res = await controller.checkInPlace(
                      placeName: name,
                      category: _selectedCategory,
                    );
                    if (!context.mounted) return;
                    if (res.accepted) _placeController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                  },
                  child: const Text('Confirmar check-in voluntário (+35 XP)'),
                ),
              ],
            ),

            // 1. Coleção (Conquistas 9 categorias + Combinações + Roleta & Semana)
            Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SegmentedButton<int>(
                    segments: const <ButtonSegment<int>>[
                      ButtonSegment<int>(value: 0, label: Text('Conquistas')),
                      ButtonSegment<int>(value: 1, label: Text('Combinações')),
                      ButtonSegment<int>(
                        value: 2,
                        label: Text('Roleta & Semana'),
                      ),
                    ],
                    selected: <int>{_collectionSubTab},
                    onSelectionChanged: (sel) {
                      if (sel.isNotEmpty) {
                        setState(() => _collectionSubTab = sel.first);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: _collectionSubTab == 0
                      ? Column(
                          children: <Widget>[
                            SizedBox(
                              height: 44,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(
                                        'Todas (${GamificationCatalog.achievements.length})',
                                      ),
                                      selected: _achFilter == null,
                                      onSelected: (_) =>
                                          setState(() => _achFilter = null),
                                    ),
                                  ),
                                  for (final cat in AchievementCategory.values)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: Text(cat.label),
                                        selected: _achFilter == cat,
                                        onSelected: (_) =>
                                            setState(() => _achFilter = cat),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: filteredAchievements.length,
                                itemBuilder: (context, index) {
                                  final ach = filteredAchievements[index];
                                  final unlocked = state.unlockedAchievementIds
                                      .contains(ach.id);
                                  final hidden = ach.secret && !unlocked;
                                  final val = GamificationEngine.metricValue(
                                    state,
                                    ach.metricKey,
                                  );
                                  return Card(
                                    child: ListTile(
                                      title: Text(
                                        hidden ? 'Conquista Secreta' : ach.title,
                                      ),
                                      subtitle: Text(
                                        hidden
                                            ? 'Continue explorando para revelar.'
                                            : '${ach.description} (${val.toString()} / ${ach.target} ${ach.unitLabel})',
                                      ),
                                      trailing: Icon(
                                        unlocked
                                            ? Icons.emoji_events
                                            : Icons.lock_outline,
                                        color: unlocked ? accent : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      : _collectionSubTab == 1
                          ? ListView(
                              padding: const EdgeInsets.all(16),
                              children: <Widget>[
                                Text(
                                  'Registro de combinações usadas (somente navegação real, sem coordenadas GPS)',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                if (state.comboUsageRecords.isEmpty)
                                  const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Text(
                                        'Nenhuma combinação registrada ainda. Conclua uma viagem ou navegue em primeiro plano com qualquer Skin + Voz.',
                                      ),
                                    ),
                                  )
                                else
                                  for (final rec in state.comboUsageRecords)
                                    Card(
                                      child: ListTile(
                                        title: Text(
                                          '${rec.skinId} + ${VoiceCatalog.byId(rec.voiceId).name}',
                                        ),
                                        subtitle: Text(
                                          '${rec.tripsCount} viagem(ns) · ${(rec.effectiveDurationSec / 60).round()} min efetivos',
                                        ),
                                        trailing: rec.relatedAchievements.isNotEmpty
                                            ? Text(
                                                '${rec.relatedAchievements.length} conquista(s)',
                                              )
                                            : null,
                                      ),
                                    ),
                              ],
                            )
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: <Widget>[
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Skin Gratuita da Semana',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        if (!state.weeklySkin.hasChosenInitial) ...<Widget>[
                                          const Text(
                                            'Escolha sua primeira skin semanal gratuita:',
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: <Widget>[
                                              for (final sid
                                                  in GamificationCatalog
                                                      .weeklyEligibleSkinIds)
                                                ActionChip(
                                                  label: Text(sid),
                                                  onPressed: () => controller
                                                      .chooseInitialWeeklySkin(
                                                    sid,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ] else
                                          Text(
                                            'Ativa: ${state.weeklySkin.activeWeeklySkinId ?? "Nenhuma"}',
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Roleta de Skins (${pendingSpins.length} giros)',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        FilledButton(
                                          onPressed: pendingSpins.isEmpty
                                              ? null
                                              : () async {
                                                  final out =
                                                      await controller.spinRoulette(
                                                    pendingSpins.first.id,
                                                  );
                                                  if (!context.mounted) return;
                                                  final msg = out.wonSkinId !=
                                                          null
                                                      ? 'Desbloqueada: ${out.wonSkinId} (${out.rarity.label})'
                                                      : 'Recompensa alternativa: +${out.fallbackXpAwarded} XP';
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(content: Text(msg)),
                                                  );
                                                },
                                          child: const Text('Girar roleta agora'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                ),
              ],
            ),

            // 2. Loja (Skins | Vozes | Planos Demo)
            Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SegmentedButton<int>(
                    segments: const <ButtonSegment<int>>[
                      ButtonSegment<int>(value: 0, label: Text('Skins')),
                      ButtonSegment<int>(value: 1, label: Text('Vozes')),
                      ButtonSegment<int>(value: 2, label: Text('Planos Demo')),
                    ],
                    selected: <int>{_storeSubTab},
                    onSelectionChanged: (sel) {
                      if (sel.isNotEmpty) {
                        setState(() => _storeSubTab = sel.first);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: _storeSubTab == 0
                      ? ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: GamificationCatalog.storeSkins.length,
                          itemBuilder: (context, index) {
                            final item = GamificationCatalog.storeSkins[index];
                            final skin = BuiltinMapSkins.all.firstWhere(
                              (s) => s.id == item.skinId,
                              orElse: () => BuiltinMapSkins.standard,
                            );
                            final access = GamificationEngine.skinAccess(
                              state,
                              item.skinId,
                            );
                            final isCurrent = activeSkin.id == skin.id;
                            return Card(
                              child: ListTile(
                                title: Text(
                                  '${skin.name} · ${item.rarity.label}',
                                ),
                                subtitle: Text(
                                  '${item.formattedPrice} · ${item.collectionTag}',
                                ),
                                trailing: access.allowed
                                    ? FilledButton.tonal(
                                        onPressed: () {
                                          ref
                                              .read(
                                                activeMapSkinControllerProvider
                                                    .notifier,
                                              )
                                              .selectSkin(skin.id);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${skin.name} aplicada sem alterar sua voz (${activeVoice.name}).',
                                              ),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          isCurrent ? 'Em uso' : 'Aplicar',
                                        ),
                                      )
                                    : FilledButton(
                                        onPressed: () async {
                                          await controller
                                              .purchaseSkinDemo(skin.id);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Compra demonstrativa concluída (${item.formattedPrice}, sem cobrança real).',
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text('Comprar (Demo)'),
                                      ),
                              ),
                            );
                          },
                        )
                      : _storeSubTab == 1
                          ? ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: VoiceCatalog.all.length,
                              itemBuilder: (context, index) {
                                final voice = VoiceCatalog.all[index];
                                final access = GamificationEngine.voiceAccess(
                                  state,
                                  voice.id,
                                );
                                final isCurrent = activeVoice.id == voice.id;
                                return Card(
                                  child: ListTile(
                                    title: Text(
                                      '${voice.name} · ${voice.category.label}',
                                    ),
                                    subtitle: Text(
                                      '${voice.languageLabel} (${voice.regionalVariant}) · ${voice.formattedPrice}\n"${voice.sampleLine}"',
                                    ),
                                    isThreeLine: true,
                                    trailing: access.allowed
                                        ? FilledButton.tonal(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    activeVoiceControllerProvider
                                                        .notifier,
                                                  )
                                                  .selectVoice(voice.id);
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Voz "${voice.name}" aplicada sem alterar sua skin (${activeSkin.name}).',
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              isCurrent ? 'Em uso' : 'Usar voz',
                                            ),
                                          )
                                        : FilledButton(
                                            onPressed: () async {
                                              await controller
                                                  .purchaseVoiceDemo(voice.id);
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Voz liberada (demo · ${voice.formattedPrice} · sem cobrança real).',
                                                  ),
                                                ),
                                              );
                                            },
                                            child: const Text('Desbloquear'),
                                          ),
                                  ),
                                );
                              },
                            )
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: <Widget>[
                                const Card(
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text(
                                      'Modo 100% Demonstrativo · Nenhuma cobrança real, Play Billing ou backend é acionado.',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text('Etapa $_subStep de 5'),
                                const SizedBox(height: 8),
                                if (_subStep == 1) ...<Widget>[
                                  SegmentedButton<SubscriptionPlanId>(
                                    segments: const <ButtonSegment<
                                        SubscriptionPlanId>>[
                                      ButtonSegment<SubscriptionPlanId>(
                                        value: SubscriptionPlanId.free,
                                        label: Text('Gratuito'),
                                      ),
                                      ButtonSegment<SubscriptionPlanId>(
                                        value: SubscriptionPlanId.monthlyDemo,
                                        label: Text('Mensal Demo'),
                                      ),
                                      ButtonSegment<SubscriptionPlanId>(
                                        value: SubscriptionPlanId.annualDemo,
                                        label: Text('Anual Demo'),
                                      ),
                                    ],
                                    selected: <SubscriptionPlanId>{_chosenPlan},
                                    onSelectionChanged:
                                        (Set<SubscriptionPlanId> sel) {
                                      if (sel.isNotEmpty) {
                                        setState(() => _chosenPlan = sel.first);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Gratuito: R\$ 0,00 · Mensal Demo: R\$ 14,90/mês · Anual Demo: R\$ 119,90/ano.',
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    onPressed: () =>
                                        setState(() => _subStep = 2),
                                    child: const Text('2. Ver benefícios'),
                                  ),
                                ] else if (_subStep < 5) ...<Widget>[
                                  Text(
                                    _subStep == 2
                                        ? 'Benefícios: troca livre entre skins e vozes demonstrativas.'
                                        : _subStep == 3
                                            ? 'Confirmar interesse no plano selecionado (${_chosenPlan.name}).'
                                            : 'Confirmação simulada local — nenhuma cobrança real.',
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    onPressed: () async {
                                      if (_subStep == 4) {
                                        await controller
                                            .activateDemoSubscription(
                                          _chosenPlan,
                                        );
                                      }
                                      setState(() => _subStep += 1);
                                    },
                                    child: Text(
                                      _subStep == 4
                                          ? '5. Ativar estado demonstrativo'
                                          : 'Avançar para etapa ${_subStep + 1}',
                                    ),
                                  ),
                                ] else ...<Widget>[
                                  Text(
                                    state.subscription.isActiveDemo
                                        ? 'Premium Demonstrativo ativo localmente.'
                                        : 'Plano Gratuito ativo.',
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () async {
                                      await controller.activateDemoSubscription(
                                        SubscriptionPlanId.free,
                                      );
                                      setState(() => _subStep = 1);
                                    },
                                    child: const Text(
                                      'Voltar ao início / Plano Gratuito',
                                    ),
                                  ),
                                ],
                              ],
                            ),
                ),
              ],
            ),

            // 3. Minha Experiência (Skin + Voz independentes)
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Minha Experiência (Skin + Voz independentes)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Trocar a skin do mapa nunca sobrescreve sua voz, e trocar a voz nunca altera o mapa.',
                        ),
                        const SizedBox(height: 12),
                        Text('Skin ativa: ${activeSkin.name} (${activeSkin.id})'),
                        const SizedBox(height: 4),
                        Text(
                          'Voz ativa: ${activeVoice.name} · ${activeVoice.languageLabel} (${activeVoice.category.label})',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Selecionar Skin liberada',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final skin in BuiltinMapSkins.all)
                      if (GamificationEngine.skinAccess(state, skin.id).allowed)
                        ChoiceChip(
                          label: Text(skin.name),
                          selected: activeSkin.id == skin.id,
                          onSelected: (_) => ref
                              .read(activeMapSkinControllerProvider.notifier)
                              .selectSkin(skin.id),
                        ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Selecionar Voz liberada',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final voice in VoiceCatalog.all)
                      if (GamificationEngine.voiceAccess(state, voice.id)
                          .allowed)
                        ChoiceChip(
                          label: Text('${voice.name} (${voice.languageCode})'),
                          selected: activeVoice.id == voice.id,
                          onSelected: (_) => ref
                              .read(activeVoiceControllerProvider.notifier)
                              .selectVoice(voice.id),
                        ),
                  ],
                ),
              ],
            ),

            // 4. Perfil, Direções Visuais A/B/C & Histórico
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${level.title} (${state.xp} XP)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: level.progressRatio),
                        const SizedBox(height: 8),
                        Text(
                          'Sequência ativa: ${state.currentStreak} dias · Pausas seguras: ${state.streakFreezeAvailable}',
                        ),
                        Text(
                          'Distância: ${state.totalDistanceKm.toStringAsFixed(1)} km · Viagens: ${state.completedTrips} · Vozes usadas: ${state.voiceUsageStats.length}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Direção Visual (Protótipos A / B / C)',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        for (final dir in DesignDirection.values)
                          RadioListTile<DesignDirection>(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: dir,
                            groupValue: state.designDirection,
                            title: Text(dir.label),
                            subtitle: Text(
                              dir == DesignDirection.premium
                                  ? 'Recomendada: contraste alto e hierarquia comercial.'
                                  : dir == DesignDirection.explorer
                                      ? 'Cartografia tática e descoberta de territórios.'
                                      : 'Colecionismo de mundos, raridades e vitrine.',
                            ),
                            onChanged: (val) {
                              if (val != null) {
                                controller.setDesignDirection(val);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Histórico recente (${state.activityHistory.length})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (final act in state.activityHistory.take(15))
                  ListTile(
                    dense: true,
                    title: Text(act.title),
                    subtitle: Text(act.detail),
                    trailing:
                        act.xpDelta > 0 ? Text('+${act.xpDelta} XP') : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
