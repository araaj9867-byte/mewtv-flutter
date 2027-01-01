import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/media.dart';
import '../services/api_service.dart';
import '../services/library_store.dart';
import '../services/mode_store.dart';
import '../theme.dart';
import '../widgets/web_player_stub.dart' if (dart.library.html) '../widgets/web_player_web.dart';

class WatchScreen extends StatefulWidget {
  final MediaItem item;
  final int season;
  final int episode;
  final List<EpisodeItem> episodes;

  const WatchScreen({
    super.key,
    required this.item,
    this.season = 1,
    this.episode = 1,
    this.episodes = const [],
  });

  @override
  State<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends State<WatchScreen> {
  late int _ep;
  String _server = 'anixo';
  String _track = 'sub';
  WebViewController? _webCtrl;

  static final _allowed = RegExp(r'^https://([a-z0-9-]+\.)*(goembed\.site|anixo\.buzz|vidcloud\.sbs)(/|$)', caseSensitive: false);

  @override
  void initState() {
    super.initState();
    _ep = widget.episode;
    LibraryStore.recordWatch(widget.item);
    _initWebView();
  }

  String get _url => ApiService.embedUrl(
        item: widget.item,
        season: widget.season,
        episode: _ep,
        animeServer: _server,
        track: _track,
      );

  void _initWebView() {
    if (kIsWeb) return;
    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (req) {
            if (_allowed.hasMatch(req.url) || req.url == 'about:blank') return NavigationDecision.navigate;
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(_url));
    _webCtrl = ctrl;
  }

  void _reload() {
    _webCtrl?.loadRequest(Uri.parse(_url));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isAnime = ModeStore.mode.value == AppMode.anime;
    final isTv = widget.item.contentType == 'tv' || isAnime;
    final size = MediaQuery.of(context).size;
    final landscape = !kIsWeb && size.width > size.height;

    final playerBox = AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: kIsWeb
            ? buildWebIframe(_url)
            : (_webCtrl != null ? WebViewWidget(controller: _webCtrl!) : const Center(child: CircularProgressIndicator(color: Colors.white))),
      ),
    );

    if (landscape) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(child: Center(child: playerBox)),
      );
    }

    return Scaffold(
      backgroundColor: MewColors.bg,
      appBar: AppBar(
        backgroundColor: MewColors.bg,
        foregroundColor: Colors.white,
        title: Text(widget.item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: size.height * 0.65),
            child: Center(child: playerBox),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (isAnime) ...[
                  Row(
                    children: [
                      _PickBtn(label: 'SUB', active: _track == 'sub', onTap: () { _track = 'sub'; _reload(); }),
                      const SizedBox(width: 8),
                      _PickBtn(label: 'DUB', active: _track == 'dub', onTap: () { _track = 'dub'; _reload(); }),
                      const Spacer(),
                      _PickBtn(label: 'SERVER 1', active: _server == 'anixo', onTap: () { _server = 'anixo'; _reload(); }),
                      const SizedBox(width: 8),
                      _PickBtn(label: 'SERVER 2', active: _server == 'vidcloud', onTap: () { _server = 'vidcloud'; _reload(); }),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (isTv && widget.episodes.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Episode $_ep', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: _ep > 1 ? () { _ep--; _reload(); } : null,
                            child: const Text('Prev'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _ep < widget.episodes.length ? () { _ep++; _reload(); } : null,
                            child: const Text('Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.episodes.map((e) {
                      final on = e.episodeNumber == _ep;
                      return GestureDetector(
                        onTap: () {
                          _ep = e.episodeNumber;
                          _reload();
                        },
                        child: Container(
                          width: 48,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: on ? Colors.white : MewColors.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: on ? Colors.white : MewColors.border),
                          ),
                          child: Text('${e.episodeNumber}', style: TextStyle(fontWeight: FontWeight.w800, color: on ? Colors.black : Colors.white)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (widget.item.overview.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(widget.item.overview, style: const TextStyle(fontSize: 13.5, height: 1.5, color: MewColors.textDim)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PickBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : MewColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? Colors.white : MewColors.border),
        ),
        child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: active ? Colors.black : MewColors.textDim)),
      ),
    );
  }
}
