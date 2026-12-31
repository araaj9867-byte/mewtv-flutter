import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/media.dart';
import '../services/api_service.dart';
import '../theme.dart';

int compareVersions(String a, String b) {
  final pa = a.split('.').map((n) => int.tryParse(n) ?? 0).toList();
  final pb = b.split('.').map((n) => int.tryParse(n) ?? 0).toList();
  final len = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < len; i++) {
    final da = i < pa.length ? pa[i] : 0;
    final db = i < pb.length ? pb[i] : 0;
    if (da != db) return da > db ? 1 : -1;
  }
  return 0;
}

class UpdateOverlay extends StatefulWidget {
  const UpdateOverlay({super.key});

  @override
  State<UpdateOverlay> createState() => _UpdateOverlayState();
}

class _UpdateOverlayState extends State<UpdateOverlay> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  AppVersionInfo? _info;
  String _current = '1.0.0';
  bool _dismissed = false;
  bool _downloading = false;
  double _progress = 0;
  String? _err;
  bool _checking = false;

  late final AnimationController _jiggle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _jiggle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _jiggle.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _info == null) _check();
  }

  Future<void> _check() async {
    if (kIsWeb || _checking) return;
    _checking = true;
    try {
      final pkg = await PackageInfo.fromPlatform();
      _current = pkg.version;
      final v = await ApiService.checkVersion();
      final url = Platform.isIOS ? v.iosUrl : v.androidUrl;
      if (url != null && url.isNotEmpty && compareVersions(v.latest, _current) > 0 && mounted) {
        setState(() => _info = v);
      }
    } catch (_) {
    } finally {
      _checking = false;
    }
  }

  Future<void> _downloadAndInstall() async {
    final info = _info;
    final url = Platform.isIOS ? info?.iosUrl : info?.androidUrl;
    if (url == null || url.isEmpty || _downloading) return;

    if (!Platform.isAndroid) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      return;
    }

    setState(() {
      _downloading = true;
      _progress = 0;
      _err = null;
    });

    try {
      final client = http.Client();
      final req = http.Request('GET', Uri.parse(url));
      final res = await client.send(req);
      if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('HTTP ${res.statusCode}');

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/MewTV-update.apk');
      if (await file.exists()) await file.delete();
      final sink = file.openWrite();

      final total = res.contentLength ?? 0;
      var received = 0;
      await for (final chunk in res.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && mounted) {
          setState(() => _progress = (received / total).clamp(0.0, 1.0));
        }
      }
      await sink.close();
      client.close();

      if (mounted) setState(() => _progress = 1.0);
      await OpenFilex.open(file.path, type: 'application/vnd.android.package-archive');
    } catch (_) {
      if (mounted) setState(() => _err = 'In-app download failed. Try again.');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null) return const SizedBox.shrink();

    final forced = compareVersions(info.minRequired, _current) > 0;
    final showModal = forced || !_dismissed;

    if (!showModal) {
      return Positioned(
        right: 14,
        bottom: 74 + MediaQuery.of(context).padding.bottom,
        child: AnimatedBuilder(
          animation: _jiggle,
          builder: (_, child) {
            final t = _jiggle.value;
            double angle = 0;
            if (t > 0.78) {
              final p = (t - 0.78) / 0.22;
              angle = 0.08 * (p < 0.25 ? 1 : p < 0.5 ? -1 : p < 0.75 ? 0.8 : -0.8);
            }
            return Transform.rotate(angle: angle, child: child);
          },
          child: GestureDetector(
            onTap: () => setState(() => _dismissed = false),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.system_update_rounded, size: 15, color: Colors.black),
                  const SizedBox(width: 6),
                  Text('Update v${info.latest}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final pct = (_progress * 100).round();
    return Positioned.fill(
      child: Material(
        color: const Color(0xD1000000),
        child: Center(
          child: Container(
            width: 340,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: MewColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MewColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: MewColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MewColors.border),
                      ),
                      child: const Icon(Icons.system_update_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(forced ? 'Update required' : 'Update available',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                          Text('v$_current → v${info.latest}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: MewColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (info.message != null && info.message!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(info.message!, style: const TextStyle(fontSize: 13.5, height: 1.45, color: MewColors.textDim)),
                ],
                if (_downloading) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 5,
                      backgroundColor: MewColors.cardHigh,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Downloading update… $pct%', style: const TextStyle(fontSize: 11.5, color: MewColors.muted)),
                ],
                if (_err != null) ...[
                  const SizedBox(height: 10),
                  Text(_err!, style: const TextStyle(fontSize: 12.5, color: Color(0xFFF87171))),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (!forced && !_downloading) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _dismissed = true),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: MewColors.border),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('Later', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _downloading ? null : _downloadAndInstall,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(_downloading ? 'Downloading $pct%' : 'Update Now', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
