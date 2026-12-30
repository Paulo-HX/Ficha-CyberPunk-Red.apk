import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_navigation_flutter/google_navigation_flutter.dart';

import '../../../core/config/app_providers.dart';
import '../../../shared/components/module_status_tile.dart';
import '../../../shared/widgets/app_card.dart';
import '../domain/navigation_poc_controller.dart';

class MapsPlaceholderView extends ConsumerWidget {
  const MapsPlaceholderView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pocState = ref.watch(navigationPocControllerProvider);
    final pocNotifier = ref.read(navigationPocControllerProvider.notifier);
    final adapter = ref.read(googleNavAdapterProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.map_outlined, color: colors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Prova Técnica — Google Navigation',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'O SDK cartográfico só inicia mediante ação explícita após verificar permissões e presença da MAPS_API_KEY restrita. Trava local da PoC: ${pocState.routeRequestsUsed}/${pocState.maxPocRouteRequests} rotas.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.8),
                ),
              ),
              if (pocState.errorMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    pocState.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    onPressed: pocState.isCheckingEnvironment
                        ? null
                        : pocNotifier.inspectPrerequisites,
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Verificar Ambiente'),
                  ),
                  OutlinedButton.icon(
                    onPressed: pocNotifier.requestLocationPermission,
                    icon: const Icon(Icons.my_location_outlined),
                    label: const Text('Permissão GPS'),
                  ),
                  OutlinedButton.icon(
                    onPressed: pocNotifier.requestNotificationPermission,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Notificações'),
                  ),
                  FilledButton.icon(
                    onPressed: pocState.isSessionActive
                        ? pocNotifier.stopSdkSession
                        : pocNotifier.startSdkSession,
                    icon: Icon(
                      pocState.isSessionActive
                          ? Icons.stop_circle_outlined
                          : Icons.play_circle_outline,
                    ),
                    label: Text(
                      pocState.isSessionActive
                          ? 'Encerrar Sessão'
                          : 'Iniciar Prova Técnica',
                    ),
                  ),
                ],
              ),
              if (pocState.isSessionActive) ...<Widget>[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: pocState.hasQuotaRemaining
                          ? pocNotifier.startNearbyGuidanceFromCurrentFix
                          : null,
                      icon: const Icon(Icons.alt_route_outlined),
                      label: const Text('Testar Rota (+500m GPS real)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: pocNotifier.toggleVoiceGuidance,
                      icon: Icon(
                        pocState.voiceEnabled
                            ? Icons.volume_up_outlined
                            : Icons.volume_off_outlined,
                      ),
                      label: Text(
                        pocState.voiceEnabled ? 'Voz: Ativa' : 'Voz: Silenciada',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (pocState.isSessionActive) ...<Widget>[
          const SizedBox(height: 16),
          SizedBox(
            height: 320,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GoogleMapsNavigationView(
                initialNavigationUIEnabledPreference:
                    NavigationUIEnabledPreference.disabled,
                initialMapColorScheme: theme.brightness == Brightness.dark
                    ? MapColorScheme.dark
                    : MapColorScheme.light,
                onViewCreated: (GoogleNavigationViewController controller) {
                  adapter.attachViewController(controller);
                  adapter.initialize();
                },
              ),
            ),
          ),
          if (pocState.latestProgress != null) ...<Widget>[
            const SizedBox(height: 12),
            AppCard(
              child: Text(
                'Guia ativa: ${pocState.isGuidanceActive ? "Sim" : "Não"} • '
                'Restante: ${pocState.latestProgress!.remainingDistanceMeters} m '
                '(${pocState.latestProgress!.remainingDurationSeconds} s)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
        if (pocState.logs.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Log Diagnóstico da PoC',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final String log in pocState.logs.reversed.take(6))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $log', style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        for (final PocCheckItem item in pocState.checks)
          ModuleStatusTile(
            title: item.title,
            subtitle: item.detail,
            stageLabel: switch (item.status) {
              PocCheckStatus.passed => 'OK',
              PocCheckStatus.blockedMissingConfig => 'Sem Chave',
              PocCheckStatus.failed => 'Falhou',
              PocCheckStatus.pendingDeviceVerification => 'Pendente',
            },
            isEnabled: item.status == PocCheckStatus.passed,
          ),
      ],
    );
  }
}
