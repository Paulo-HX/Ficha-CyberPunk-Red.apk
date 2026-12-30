import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../destinations/presentation/destinations_view.dart';
import '../../gamification/data/gamification_repository.dart';
import '../../gamification/presentation/gamification_hub_page.dart';
import '../../location/presentation/location_status_view.dart';
import '../../map_skins/domain/active_map_skin_controller.dart';
import '../../map_skins/presentation/map_skins_gallery_page.dart';
import '../../maps/presentation/maps_placeholder_view.dart';
import '../../navigation/presentation/navigation_placeholder_view.dart';
import '../../settings/presentation/settings_view.dart';
import '../../voice/domain/controlled_voice_orchestrator.dart';

class HomeShellPage extends ConsumerStatefulWidget {
  const HomeShellPage({super.key});

  @override
  ConsumerState<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends ConsumerState<HomeShellPage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    MapsPlaceholderView(),
    LocationStatusView(),
    DestinationsView(),
    NavigationPlaceholderView(),
    SettingsView(),
  ];

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(activeMapSkinControllerProvider.notifier).initialize();
      ref.read(activeVoiceControllerProvider.notifier).initialize();
      ref.read(gamificationControllerProvider.notifier).initialize();
    });
  }

  void _openSkinsGallery() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const MapSkinsGalleryPage(),
      ),
    );
  }

  void _openGamificationHub() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const GamificationHubPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeSkin = ref.watch(
      activeMapSkinControllerProvider.select((s) => s.activeSkin),
    );
    final activeVoice = ref.watch(activeVoiceControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: false,
        actions: <Widget>[
          IconButton(
            tooltip: 'Hub · ${activeSkin.name} + ${activeVoice.name}',
            onPressed: _openGamificationHub,
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: 'Personalização do mapa (${activeSkin.name})',
            onPressed: _openSkinsGallery,
            icon: const Icon(Icons.palette_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.gps_fixed_outlined),
            selectedIcon: Icon(Icons.gps_fixed),
            label: 'GPS',
          ),
          NavigationDestination(
            icon: Icon(Icons.alt_route_outlined),
            selectedIcon: Icon(Icons.alt_route),
            label: 'Destinos',
          ),
          NavigationDestination(
            icon: Icon(Icons.navigation_outlined),
            selectedIcon: Icon(Icons.navigation),
            label: 'Navegar',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
