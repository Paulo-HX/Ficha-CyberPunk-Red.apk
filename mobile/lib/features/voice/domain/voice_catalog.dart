import 'package:equatable/equatable.dart';

import '../../gamification/domain/gamification_models.dart';
import '../../map_skins/data/builtin_map_skins.dart';

enum VoiceCategory {
  classic('Clássica'),
  adventurer('Aventureira'),
  urban('Urbana'),
  futuristic('Futurista'),
  retro('Retrô'),
  sport('Esportiva'),
  minimalist('Minimalista');

  const VoiceCategory(this.label);
  final String label;
}

class VoicePreset extends Equatable {
  const VoicePreset({
    required this.id,
    required this.name,
    required this.category,
    required this.thematicCluster,
    required this.suggestedSkinId,
    required this.languageCode,
    required this.languageLabel,
    required this.regionalVariant,
    required this.personalitySummary,
    required this.sampleLine,
    required this.rarity,
    required this.demoPriceBrl,
    required this.isAlwaysFree,
    required this.isStarterUnlocked,
    required this.isPremiumExclusive,
    required this.accentColorHex,
    this.unlockHint,
  });

  final String id;
  final String name;
  final VoiceCategory category;
  final String thematicCluster; // classic | urban | retro | futuristic | explorer | sport
  final String suggestedSkinId;
  final String languageCode;
  final String languageLabel;
  final String regionalVariant;
  final String personalitySummary;
  final String sampleLine;
  final SkinRarity rarity;
  final double demoPriceBrl;
  final bool isAlwaysFree;
  final bool isStarterUnlocked;
  final bool isPremiumExclusive;
  final int accentColorHex;
  final String? unlockHint;

  String get formattedPrice => isAlwaysFree
      ? 'Gratuita'
      : 'R\$ ${demoPriceBrl.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        category,
        thematicCluster,
        languageCode,
        rarity,
        demoPriceBrl,
        isAlwaysFree,
        isStarterUnlocked,
        isPremiumExclusive,
      ];
}

class VoiceCatalog {
  const VoiceCatalog._();

  static const String defaultVoiceId = 'voz-classica';

  static const List<VoicePreset> all = <VoicePreset>[
    VoicePreset(
      id: 'voz-classica',
      name: 'Voz Clássica',
      category: VoiceCategory.classic,
      thematicCluster: 'classic',
      suggestedSkinId: BuiltinMapSkins.standardId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Neutra · Nacional',
      personalitySummary:
          'Dicção cristalina e fallback nativo garantido do Google Navigation SDK.',
      sampleLine:
          'Em duzentos metros, vire à direita na Avenida Paulista e siga pela faixa central.',
      rarity: SkinRarity.common,
      demoPriceBrl: 0,
      isAlwaysFree: true,
      isStarterUnlocked: true,
      isPremiumExclusive: false,
      accentColorHex: 0xFF2563EB,
    ),
    VoicePreset(
      id: 'voz-explorador-atlas',
      name: 'Bússola Aberta',
      category: VoiceCategory.adventurer,
      thematicCluster: 'explorer',
      suggestedSkinId: BuiltinMapSkins.frontierLedgerId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Descontraída · Estrada',
      personalitySummary:
          'Tom leve de copiloto explorador para rotas longas e descobertas.',
      sampleLine:
          'Novo trecho à frente! Em trezentos metros, entre na saída à esquerda.',
      rarity: SkinRarity.common,
      demoPriceBrl: 0,
      isAlwaysFree: true,
      isStarterUnlocked: true,
      isPremiumExclusive: false,
      accentColorHex: 0xFFD97706,
    ),
    VoicePreset(
      id: 'voz-minimal-direta',
      name: 'Sinal Direto',
      category: VoiceCategory.minimalist,
      thematicCluster: 'classic',
      suggestedSkinId: BuiltinMapSkins.obsidianGridId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Objetiva · Direta',
      personalitySummary:
          'Instruções curtas e objetivas, reduzindo excesso verbal na via.',
      sampleLine: 'Duzentos metros. Direita na próxima via.',
      rarity: SkinRarity.common,
      demoPriceBrl: 4.9,
      isAlwaysFree: false,
      isStarterUnlocked: true,
      isPremiumExclusive: false,
      accentColorHex: 0xFF94A3B8,
      unlockHint: 'Liberada inicialmente para combinações minimalistas.',
    ),
    VoicePreset(
      id: 'voz-urban-neon',
      name: 'Urban Neon Voice',
      category: VoiceCategory.urban,
      thematicCluster: 'urban',
      suggestedSkinId: BuiltinMapSkins.urbanNeonId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Metrópole · Moderna',
      personalitySummary:
          'Cadência ágil de tráfego urbano para leitura rápida em avenidas.',
      sampleLine:
          'Cruzamento adiante. Mantenha-se na esquerda e acesse em cento e cinquenta metros.',
      rarity: SkinRarity.rare,
      demoPriceBrl: 6.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFF00E5FF,
      unlockHint: 'Desbloqueada ao concluir 1 viagem real ou na Loja.',
    ),
    VoicePreset(
      id: 'voz-retro-synth',
      name: 'Retro Synth Voice',
      category: VoiceCategory.retro,
      thematicCluster: 'retro',
      suggestedSkinId: BuiltinMapSkins.retroSynthwaveId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Sintetizada · Nostálgica',
      personalitySummary:
          'Entonação grave e cadenciada inspirada em painéis digitais retrô.',
      sampleLine:
          'Rota noturna confirmada. Em quatrocentos metros, entre na pista expressa.',
      rarity: SkinRarity.rare,
      demoPriceBrl: 8.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFFFF4FB3,
      unlockHint: 'Desbloqueada com 1 check-in voluntário ou na Loja.',
    ),
    VoicePreset(
      id: 'voz-cyber-city',
      name: 'Cyber City Voice',
      category: VoiceCategory.futuristic,
      thematicCluster: 'futuristic',
      suggestedSkinId: BuiltinMapSkins.cyberCityId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Sintética · Precisão',
      personalitySummary:
          'Assistente tática limpa que destaca saídas e faixas com clareza.',
      sampleLine:
          'Telemetria estável. Em trezentos metros, acesse o viaduto à direita.',
      rarity: SkinRarity.epic,
      demoPriceBrl: 11.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFF22D3EE,
      unlockHint: 'Desbloqueada na sua primeira combinação em rota ou na Loja.',
    ),
    VoicePreset(
      id: 'voz-concrete-harbor',
      name: 'Concrete Harbor Voice',
      category: VoiceCategory.urban,
      thematicCluster: 'urban',
      suggestedSkinId: BuiltinMapSkins.slateHarborId,
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      regionalVariant: 'Porto · Metrópole',
      personalitySummary:
          'Voz urbana firme em inglês norte-americano para trajetos multilíngues.',
      sampleLine:
          'In three hundred meters, keep right toward the harbor bridge.',
      rarity: SkinRarity.rare,
      demoPriceBrl: 9.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFF5B7A8C,
      unlockHint: 'Desbloqueada aos 5 km validados ou na Loja.',
    ),
    VoicePreset(
      id: 'voz-neon-riviera',
      name: 'Neon Riviera Voice',
      category: VoiceCategory.adventurer,
      thematicCluster: 'explorer',
      suggestedSkinId: BuiltinMapSkins.sunsetCausewayId,
      languageCode: 'pt-BR',
      languageLabel: 'Português (Brasil)',
      regionalVariant: 'Litoral · Solar',
      personalitySummary:
          'Copiloto calorosa com ritmo fluido de estrada costeira ao pôr do sol.',
      sampleLine:
          'Siga pela orla por mais quinhentos metros e vire à esquerda na avenida.',
      rarity: SkinRarity.epic,
      demoPriceBrl: 12.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFFEC4899,
    ),
    VoicePreset(
      id: 'voz-golden-state',
      name: 'Golden State Voice',
      category: VoiceCategory.adventurer,
      thematicCluster: 'explorer',
      suggestedSkinId: BuiltinMapSkins.azureKeysId,
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      regionalVariant: 'Costa Oeste · Aberta',
      personalitySummary:
          'Cadência aberta de rodovia costeira em inglês, clara em vias expressas.',
      sampleLine:
          'Merge onto the coastal avenue in two hundred meters and continue straight.',
      rarity: SkinRarity.epic,
      demoPriceBrl: 12.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: false,
      accentColorHex: 0xFF2BAFB4,
    ),
    VoicePreset(
      id: 'voz-iron-borough',
      name: 'Iron Borough Voice',
      category: VoiceCategory.sport,
      thematicCluster: 'sport',
      suggestedSkinId: BuiltinMapSkins.amberPursuitId,
      languageCode: 'en-US',
      languageLabel: 'English (US)',
      regionalVariant: 'Industrial · Direta',
      personalitySummary:
          'Ritmo energético para interseções rápidas e trechos expressos.',
      sampleLine:
          'Sharper turn ahead in one hundred meters. Take the ramp on the left.',
      rarity: SkinRarity.legendary,
      demoPriceBrl: 16.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: true,
      accentColorHex: 0xFFF59E0B,
    ),
    VoicePreset(
      id: 'voz-pacific-horizon',
      name: 'Pacific Horizon Voice',
      category: VoiceCategory.classic,
      thematicCluster: 'classic',
      suggestedSkinId: BuiltinMapSkins.midnightDriftId,
      languageCode: 'pt-PT',
      languageLabel: 'Português (Europeu)',
      regionalVariant: 'Atlântica · Serena',
      personalitySummary:
          'Pronúncia europeia serena, incluída gratuitamente para prática poliglota.',
      sampleLine:
          'A trezentos metros, siga em frente pela rotunda e tome a segunda saída.',
      rarity: SkinRarity.rare,
      demoPriceBrl: 0,
      isAlwaysFree: true,
      isStarterUnlocked: true,
      isPremiumExclusive: false,
      accentColorHex: 0xFF38BDF8,
      unlockHint: 'Gratuita inicial para desbloquear a conquista Poliglota.',
    ),
    VoicePreset(
      id: 'voz-tropic-pulse',
      name: 'Tropic Pulse Voice',
      category: VoiceCategory.sport,
      thematicCluster: 'sport',
      suggestedSkinId: BuiltinMapSkins.phosphorWastesId,
      languageCode: 'es-ES',
      languageLabel: 'Español',
      regionalVariant: 'Energética · Ritmo Vivo',
      personalitySummary:
          'Entonação vibrante em espanhol para viagens e trajetos urbanos.',
      sampleLine:
          'En doscientos metros, gira a la izquierda hacia el bulevar central.',
      rarity: SkinRarity.legendary,
      demoPriceBrl: 15.9,
      isAlwaysFree: false,
      isStarterUnlocked: false,
      isPremiumExclusive: true,
      accentColorHex: 0xFF1BFF80,
    ),
  ];

  static VoicePreset byId(String? id) {
    for (final v in all) {
      if (v.id == id) return v;
    }
    return all.first;
  }

  static String resolveSkinThematicCluster(String skinId) {
    switch (skinId) {
      case BuiltinMapSkins.urbanNeonId:
      case BuiltinMapSkins.slateHarborId:
      case BuiltinMapSkins.amberPursuitId:
        return 'urban';
      case BuiltinMapSkins.retroSynthwaveId:
      case BuiltinMapSkins.phosphorWastesId:
        return 'retro';
      case BuiltinMapSkins.cyberCityId:
      case BuiltinMapSkins.obsidianGridId:
      case BuiltinMapSkins.midnightDriftId:
        return 'futuristic';
      case BuiltinMapSkins.sunsetCausewayId:
      case BuiltinMapSkins.azureKeysId:
      case BuiltinMapSkins.frontierLedgerId:
        return 'explorer';
      case BuiltinMapSkins.standardId:
      default:
        return 'classic';
    }
  }
}
