import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../domain/services/prompt_builder.dart';

/// Embedded mobile browser screen with scheme validation, current-URL tracking,
/// navigation history controls, and external browser fallback action.
class InAppWebScreen extends StatefulWidget {
  const InAppWebScreen({
    super.key,
    required this.url,
    required this.title,
  });

  final Uri url;
  final String title;

  @override
  State<InAppWebScreen> createState() => _InAppWebScreenState();
}

class _InAppWebScreenState extends State<InAppWebScreen> {
  late final WebViewController _controller;
  late Uri _currentUrl;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final Uri? target = Uri.tryParse(request.url);
            if (target == null || !AiPromptBuilder.isAllowedWebUri(target)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (String url) {
            final Uri? parsed = Uri.tryParse(url);
            if (parsed != null && AiPromptBuilder.isAllowedWebUri(parsed)) {
              _currentUrl = parsed;
            }
          },
        ),
      );

    if (AiPromptBuilder.isAllowedWebUri(widget.url)) {
      _controller.loadRequest(widget.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () async {
              if (await _controller.canGoBack()) {
                await _controller.goBack();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: () async {
              if (await _controller.canGoForward()) {
                await _controller.goForward();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _controller.reload,
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: () {
              if (AiPromptBuilder.isAllowedWebUri(_currentUrl)) {
                launchUrl(_currentUrl, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
