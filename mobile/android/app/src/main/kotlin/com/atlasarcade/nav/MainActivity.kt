package com.atlasarcade.nav

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Activity principal com:
 * 1) Canal nativo reservado para diagnóstico Android / fallback Kotlin da navegação.
 * 2) Canal isolado de preferências locais para persistência do ID da skin visual selecionada.
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val NATIVE_NAV_CHANNEL = "com.atlasarcade.nav/native_navigation"
        private const val MAPS_METADATA_KEY = "com.google.android.geo.API_KEY"
        private const val SKIN_PREFS_CHANNEL = "com.atlasarcade.nav/skin_preferences"
        private const val SKIN_PREFS_FILE = "atlas_map_skins"
        private const val KEY_ACTIVE_SKIN_ID = "active_skin_id"
        private const val KEY_ACTIVE_VOICE_ID = "active_voice_id"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NATIVE_NAV_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPlatformCapabilities" -> {
                    val hasMapsKey = hasNonEmptyMapsApiKey()
                    result.success(
                        mapOf(
                            "platform" to "android",
                            "sdkInt" to Build.VERSION.SDK_INT,
                            "meetsMinSdk24" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N),
                            "hasMapsApiKey" to hasMapsKey,
                            "nativeBridgeReady" to true,
                        ),
                    )
                }

                "initializeNativeNavigation",
                "startNativeGuidance",
                "stopNativeGuidance" -> {
                    result.error(
                        "FALLBACK_NOT_ACTIVATED",
                        "Fallback nativo Kotlin preparado, mas aguarda aprovação explícita caso o plugin Flutter seja substituído.",
                        null,
                    )
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SKIN_PREFS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            val prefs = applicationContext.getSharedPreferences(
                SKIN_PREFS_FILE,
                Context.MODE_PRIVATE,
            )
            when (call.method) {
                "getActiveSkinId" -> {
                    result.success(prefs.getString(KEY_ACTIVE_SKIN_ID, null))
                }

                "setActiveSkinId" -> {
                    val skinId = call.argument<String>("skinId")
                    if (skinId.isNullOrBlank()) {
                        result.error("INVALID_SKIN_ID", "Identificador de skin inválido.", null)
                    } else {
                        prefs.edit().putString(KEY_ACTIVE_SKIN_ID, skinId).apply()
                        result.success(null)
                    }
                }

                "getActiveVoiceId" -> {
                    result.success(prefs.getString(KEY_ACTIVE_VOICE_ID, null))
                }

                "setActiveVoiceId" -> {
                    val voiceId = call.argument<String>("voiceId")
                    if (voiceId.isNullOrBlank()) {
                        result.error("INVALID_VOICE_ID", "Identificador de voz inválido.", null)
                    } else {
                        prefs.edit().putString(KEY_ACTIVE_VOICE_ID, voiceId).apply()
                        result.success(null)
                    }
                }

                "getGamificationState" -> {
                    result.success(prefs.getString("gamification_state_v1", null))
                }

                "setGamificationState" -> {
                    val payload = call.argument<String>("payload")
                    if (payload == null) {
                        result.error("INVALID_PAYLOAD", "Estado de gamificação ausente.", null)
                    } else {
                        prefs.edit().putString("gamification_state_v1", payload).apply()
                        result.success(null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun hasNonEmptyMapsApiKey(): Boolean {
        return try {
            val appInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getApplicationInfo(
                    packageName,
                    PackageManager.ApplicationInfoFlags.of(PackageManager.GET_META_DATA.toLong()),
                )
            } else {
                packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
            }
            val rawKey = appInfo.metaData?.getString(MAPS_METADATA_KEY)?.trim()
            !rawKey.isNullOrEmpty() && !rawKey.startsWith("\${")
        } catch (_: Exception) {
            false
        }
    }
}
