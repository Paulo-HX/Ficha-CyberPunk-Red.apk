import 'package:flutter/material.dart';
import 'package:google_navigation_flutter/google_navigation_flutter.dart';

import 'skin_renderer_adapter.dart';

/// Ponte isolada entre [SkinRendererAdapter] e o [GoogleNavigationViewController]
/// do plugin `google_navigation_flutter ^0.13.0`.
///
/// Mantida fora de `google_nav_adapter.dart` para NÃO modificar GPS, rotas,
/// sessão de navegação ou voz. Utiliza exclusivamente métodos públicos
/// documentados do plugin:
/// - `setMapStyle(String? styleJson)` (lança `MapStyleException` em JSON inválido)
/// - `setMapColorScheme(MapColorScheme)`
/// - `setForceNightMode(NavigationForceNightMode)`
/// - `setBuildingsEnabled(bool)`
/// - `setTrafficEnabled(bool)`
class GoogleNavigationStyleBridge implements MapStyleTarget {
  GoogleNavigationStyleBridge(this._controller);

  final GoogleNavigationViewController _controller;

  @override
  SdkStyleCapabilities get capabilities =>
      SdkStyleCapabilities.googleNavigationFlutter013;

  @override
  Future<void> applyMapStyleJson(String? styleJson) async {
    try {
      await _controller.setMapStyle(styleJson);
    } on MapStyleException catch (error) {
      throw MapStyleApplicationException(
        'JSON de estilo rejeitado pelo Google Navigation SDK.',
        cause: error,
      );
    }
  }

  @override
  Future<void> applyColorScheme(Brightness brightness) async {
    await _controller.setMapColorScheme(
      brightness == Brightness.dark
          ? MapColorScheme.dark
          : MapColorScheme.light,
    );
  }

  @override
  Future<void> applyNavigationNightMode(Brightness? forcedBrightness) async {
    final mode = switch (forcedBrightness) {
      Brightness.dark => NavigationForceNightMode.forceNight,
      Brightness.light => NavigationForceNightMode.forceDay,
      null => NavigationForceNightMode.auto,
    };
    await _controller.setForceNightMode(mode);
  }

  @override
  Future<void> setBuildingsEnabled(bool enabled) async {
    await _controller.setBuildingsEnabled(enabled);
  }

  @override
  Future<void> setTrafficEnabled(bool enabled) async {
    await _controller.setTrafficEnabled(enabled);
  }
}
