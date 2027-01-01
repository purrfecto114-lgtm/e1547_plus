package net.e1547

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.view.WindowManager
import androidx.biometric.BiometricManager
import androidx.core.content.FileProvider
import androidx.core.hardware.fingerprint.FingerprintManagerCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    // The pending result of a local network permission request, completed
    // from onRequestPermissionsResult once the user answers the dialog.
    private var localNetworkResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // The secure display used to arm itself only when the dart side's
        // first frame landed — a pause before that left the switcher its
        // snapshot, and on LineageOS the recents task takes it earlier
        // still. The flag now rides the window from the very first
        // frame: the preferences the dart settings write are plain xml,
        // readable here without waiting for the engine. Verified only
        // by design so far — real-device confirmation on LineageOS
        // pending (待真机验证). A rooted reader with an LSPosed
        // screenshot module defeats both paths by design; that is out
        // of the app's hands.
        val secure = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getBoolean("flutter.secureDisplay", false)
        if (secure) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                // Android 13's own switcher switch: some builds —
                // LineageOS among them — snapshot the task outside the
                // FLAG_SECURE path, and this is the switch they answer.
                setRecentsScreenshotEnabled(false)
            }
        }
    }

    // The framework fingerprint manager is deprecated on newer releases,
    // where it no longer routes to real hardware; the probe only asks it
    // on the old releases that still do.
    @Suppress("DEPRECATION")
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The in-app updater hands its verified download to the system
        // installer through its own channel — the dart side speaks to
        // "e1547/install" (lib/settings/data/installer_platform.dart), and
        // the handler rode the biometrics channel since rc.8, where the
        // dart call met no handler and died as "the host does not install
        // apks" on every in-app install.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "e1547/install")
            .setMethodCallHandler { call, result ->
                if (call.method != "installApk") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("invalid_arguments", "path is required", null)
                    return@setMethodCallHandler
                }
                installApk(path, result)
            }

        // The galleries claim a band of the screen edges back from the
        // system's back gesture: android caps what an app may exclude
        // per edge and silently ignores anything beyond it, so the
        // answer is information — a host that refuses the claim keeps
        // its gestures whole, and the dart side's own verdict concedes
        // the edges either way.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "e1547/gesture",
        )
            .setMethodCallHandler { call, result ->
                if (call.method != "setGestureExclusionRects") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                val raw = (call.arguments as? Map<*, *>)?.get("rects")
                val rects = ((raw as? List<*>) ?: emptyList<Nothing>())
                    .mapNotNull { entry ->
                        val map = entry as? Map<*, *> ?: return@mapNotNull null
                        val left = (map["left"] as? Number)?.toInt()
                            ?: return@mapNotNull null
                        val top = (map["top"] as? Number)?.toInt()
                            ?: return@mapNotNull null
                        val right = (map["right"] as? Number)?.toInt()
                            ?: return@mapNotNull null
                        val bottom = (map["bottom"] as? Number)?.toInt()
                            ?: return@mapNotNull null
                        android.graphics.Rect(left, top, right, bottom)
                    }
                window.decorView.systemGestureExclusionRects = rects
                result.success(true)
            }

        // local_auth probes biometrics through androidx.biometric, which
        // collapses several legacy failure modes into "no biometrics" and
        // can report an empty device on old android releases even when the
        // reader holds enrolled prints. This probe asks every available
        // signal directly, so the settings page can fall back to it.
        //
        // Each signal is isolated in its own runCatching: older OEM builds
        // guard parts of the fingerprint service, and one throwing probe
        // must not erase what the others still know. A probe that failed
        // reports null instead of false so the Dart side can tell the
        // answers apart.
        //
        // The framework probes exist because the compatibility layer can
        // stop answering: androidx.core turned FingerprintManagerCompat
        // into a no-op that always reports false (1.18), which silently
        // disabled every compat-based signal on the old releases that
        // still route through it. The framework fingerprint manager is
        // reached through reflection on those releases, where it keeps
        // working after the api 37 sdk removed the class.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "e1547/biometrics")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // The cronet engine ignores the android system proxy, so
                    // users behind one (wifi proxy settings, local proxy apps)
                    // cannot reach hosts their proxy would unlock. The dart
                    // side asks for the system proxy and routes through an
                    // adapter that honors it when one is set.
                    "systemProxy" -> {
                        fun probe(block: () -> Any?): Any? =
                            try {
                                block()
                            } catch (e: Exception) {
                                null
                            }
                        // Settings records the proxy as "host:port"; an ipv6
                        // host arrives bracketed ("[::1]:8080"), which a
                        // split on ":" would shred into an empty host.
                        val proxy: String? = probe {
                            android.provider.Settings.Global.getString(
                                contentResolver,
                                android.provider.Settings.Global.HTTP_PROXY,
                            )
                        } as String?
                        val host: String? = proxy?.let { proxyHost(it) }
                        val port: Int? = proxy?.let { proxyPort(it) }
                        result.success(
                            mapOf(
                                "host" to host,
                                "port" to port,
                            )
                        )
                    }
                    "fingerprintState" -> {
                        fun probe(block: () -> Any?): Any? =
                            try {
                                block()
                            } catch (e: Exception) {
                                null
                            }
                    // The framework manager is only asked on releases
                    // whose biometric stack still routes through the
                    // fingerprint service. The class is compiled out of
                    // the api 37 sdk (the release removed the legacy
                    // hardware surface), so the probe runs through
                    // reflection — the class stays present on those
                    // devices' runtime images, and any missing piece
                    // reports null like every other failed probe.
                    val framework: Any? =
                        if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.P) {
                            probe { getSystemService("fingerprint") }
                        } else {
                            null
                        }
                        result.success(
                            mapOf(
                                "hardware" to probe {
                                    FingerprintManagerCompat.from(this@MainActivity).isHardwareDetected
                                },
                                "enrolled" to probe {
                                    FingerprintManagerCompat.from(this@MainActivity).hasEnrolledFingerprints()
                                },
                                "frameworkHardware" to probe {
                                    framework?.let { manager ->
                                        manager.javaClass
                                            .getMethod("isHardwareDetected")
                                            .invoke(manager) as? Boolean
                                    }
                                },
                                "frameworkEnrolled" to probe {
                                    framework?.let { manager ->
                                        manager.javaClass
                                            .getMethod("hasEnrolledFingerprints")
                                            .invoke(manager) as? Boolean
                                    }
                                },
                                "weak" to probe {
                                    BiometricManager.from(this@MainActivity).canAuthenticate(
                                        BiometricManager.Authenticators.BIOMETRIC_WEAK,
                                    )
                                },
                                "strong" to probe {
                                    BiometricManager.from(this@MainActivity).canAuthenticate(
                                        BiometricManager.Authenticators.BIOMETRIC_STRONG,
                                    )
                                },
                            )
                        )
                    }
                    // Android 17 (API level 37) makes ACCESS_LOCAL_NETWORK
                    // a runtime permission for apps targeting it, and a
                    // proxy can sit on the local network (a router, or a
                    // local proxy app). The dart side calls this once it
                    // resolved such a host; older releases have no such
                    // permission, so they answer granted right away. The
                    // sdk check uses the literal because the new release's
                    // VERSION_CODES name is not worth guessing at.
                    "requestLocalNetworkPermission" -> {
                        val permission = "android.permission.ACCESS_LOCAL_NETWORK"
                        if (Build.VERSION.SDK_INT < 37 ||
                            checkSelfPermission(permission) ==
                                android.content.pm.PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            // A second request while one is pending answers
                            // the first one as refused instead of leaving
                            // its caller waiting on a reply that never comes.
                            localNetworkResult?.let { stale ->
                                runCatching { stale.success(false) }
                            }
                            localNetworkResult = result
                            requestPermissions(arrayOf(permission), LOCAL_NETWORK_REQUEST)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "e1547/player")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBrightness" -> {
                        val lp = window.attributes
                        val current = lp.screenBrightness
                        if (current >= 0f) {
                            result.success(current.toDouble())
                        } else {
                            val sys = try {
                                android.provider.Settings.System.getInt(
                                    contentResolver,
                                    android.provider.Settings.System.SCREEN_BRIGHTNESS,
                                ) / 255.0
                            } catch (e: Exception) {
                                0.5
                            }
                            result.success(sys.coerceIn(0.0, 1.0))
                        }
                    }
                    "setBrightness" -> {
                        val value = (call.argument<Number>("value"))?.toFloat()
                        if (value == null) {
                            result.error("invalid_arguments", "value is required", null)
                            return@setMethodCallHandler
                        }
                        val lp = window.attributes
                        lp.screenBrightness = if (value < 0f) -1f else value.coerceIn(0.01f, 1.0f)
                        window.attributes = lp
                        result.success(true)
                    }
                    "getVolume" -> {
                        val audio = getSystemService(android.content.Context.AUDIO_SERVICE)
                            as? android.media.AudioManager
                        if (audio == null) {
                            result.success(1.0)
                            return@setMethodCallHandler
                        }
                        val max = audio.getStreamMaxVolume(android.media.AudioManager.STREAM_MUSIC)
                        val cur = audio.getStreamVolume(android.media.AudioManager.STREAM_MUSIC)
                        result.success(if (max > 0) cur.toDouble() / max.toDouble() else 1.0)
                    }
                    "setVolume" -> {
                        val value = (call.argument<Number>("value"))?.toDouble()
                        if (value == null) {
                            result.error("invalid_arguments", "value is required", null)
                            return@setMethodCallHandler
                        }
                        val audio = getSystemService(android.content.Context.AUDIO_SERVICE)
                            as? android.media.AudioManager
                        if (audio != null) {
                            val max = audio.getStreamMaxVolume(android.media.AudioManager.STREAM_MUSIC)
                            val target = (value.coerceIn(0.0, 1.0) * max).toInt()
                            audio.setStreamVolume(android.media.AudioManager.STREAM_MUSIC, target, 0)
                        }
                        // A false tells the Dart side to fall back to the
                        // player's own volume, the way a missing audio
                        // service must.
                        result.success(audio != null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // The in-app updater's verified download becomes an install here.
    // The digest check already proved the bytes are what GitHub serves;
    // the signature check below proves they are signed with the same
    // key as the running app, so a re-signed package cannot ride the
    // updater in. The install intent itself is user-initiated (the
    // dialog's install button), which is also what Android 14+'s
    // background activity launch rules require.
    @Suppress("DEPRECATION")
    private fun installApk(path: String, result: MethodChannel.Result) {
        try {
            val file = File(path)
            if (!file.isFile) {
                result.error("file_missing", "the download is gone", null)
                return
            }
            // Signature pre-check: the downloaded apk's signer must
            // match the running app's. An unsigned or re-signed package
            // is refused here, before the installer dialog ever shows.
            // Archive files collect their signatures only under the
            // legacy GET_SIGNATURES flag on many android versions —
            // GET_SIGNING_CERTIFICATES alone leaves the archive's
            // signingInfo null on them, and the updater then refused
            // its own verified download as a forgery (issue #41's
            // "cannot install over" report). Both flags together make
            // every version that honors either answer, and the
            // signatures array is the fallback the old releases
            // populate.
            val pm = packageManager
            val signFlags = PackageManager.GET_SIGNING_CERTIFICATES or
                PackageManager.GET_SIGNATURES

            fun signerOf(info: android.content.pm.PackageInfo?): Set<String>? {
                val signers = info?.signingInfo?.apkContentsSigners
                    ?: info?.signatures
                return signers
                    ?.map { it.toCharsString() }
                    ?.toSet()
                    ?.takeIf { it.isNotEmpty() }
            }
            val ownSigner = signerOf(pm.getPackageInfo(packageName, signFlags))
            val downloadedSigner = signerOf(pm.getPackageArchiveInfo(path, signFlags))
            if (ownSigner == null || downloadedSigner == null || ownSigner != downloadedSigner) {
                result.error(
                    "signature_mismatch",
                    "the downloaded apk is signed by a different key",
                    null,
                )
                return
            }
            // Hand the file to the system installer through the
            // FileProvider; a bare file:// uri dies on
            // FileUriExposedException since Android 7.
            val uri: Uri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                file,
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            // Package visibility can hide handlers from resolveActivity
            // on Android 11+ — a package installer it cannot see is
            // discovered by trying instead of asking.
            startActivity(intent)
            result.success(true)
        } catch (e: ActivityNotFoundException) {
            result.error("no_installer", "no package installer is available", null)
        } catch (e: Exception) {
            result.error("install_failed", e.message, null)
        }
    }

    // This is a hack to prevent media_kit from hard-crashing the app
    override fun finishAfterTransition() {
        moveTaskToBack(true)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == LOCAL_NETWORK_REQUEST) {
            localNetworkResult?.let { pending ->
                // A dead channel (the activity went away before the user
                // answered) must not take the app down.
                runCatching {
                    pending.success(
                        grantResults.firstOrNull() ==
                            android.content.pm.PackageManager.PERMISSION_GRANTED,
                    )
                }
            }
            localNetworkResult = null
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onDestroy() {
        // A permission dialog still open when the activity goes away would
        // otherwise leave the dart side waiting on an answer forever.
        localNetworkResult?.let { pending ->
            runCatching { pending.success(false) }
        }
        localNetworkResult = null
        super.onDestroy()
    }

    // The proxy setting's host part: a bracketed ipv6 literal loses its
    // brackets, a plain "host:port" keeps everything before the last colon.
    private fun proxyHost(value: String): String? {
        val text = value.trim().substringAfter("://")
        if (text.startsWith("[")) {
            return Regex("^\\[([^]]+)]").find(text)?.groupValues?.get(1)
        }
        return text.substringBeforeLast(':').takeIf { it.isNotEmpty() }
    }

    // The proxy setting's port part, or null when it names none (a bare
    // host, or a pac url the setting does not carry as host:port at all).
    private fun proxyPort(value: String): Int? {
        val text = value.trim().substringAfter("://")
        val port = if (text.startsWith("[")) {
            text.substringAfter("]:", "")
        } else {
            text.substringAfterLast(':', "")
        }
        return port.toIntOrNull()
    }

    private companion object {
        // A distinctive request code, so plugins listening through the
        // flutter registry never mistake this answer for theirs.
        const val LOCAL_NETWORK_REQUEST = 41505
    }
}
