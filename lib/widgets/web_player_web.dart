import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Widget buildWebIframe(String url) {
  final viewType = 'mewtv-iframe-${url.hashCode}';
  ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) {
    final iframe = web.document.createElement('iframe') as web.HTMLIFrameElement;
    iframe.src = url;
    iframe.style.border = 'none';
    iframe.style.width = '100%';
    iframe.style.height = '100%';
    iframe.allow = 'autoplay; fullscreen; encrypted-media; picture-in-picture';
    iframe.allowFullscreen = true;
    return iframe;
  });
  return HtmlElementView(key: ValueKey(url), viewType: viewType);
}
