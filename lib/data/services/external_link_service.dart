import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/services/prompt_builder.dart';

/// Handles launching external URLs safely across mobile, desktop, and web,
/// as well as sharing text snippets via the OS share sheet.
abstract interface class ExternalLinkService {
  Future<void> openUri(
    BuildContext context,
    Uri uri, {
    bool preferInAppWebView = true,
    required Future<void> Function(BuildContext context, Uri uri)
        inAppWebViewBuilder,
  });

  Future<void> shareText({required String text, required String subject});
}

class PlatformExternalLinkService implements ExternalLinkService {
  bool get _supportsEmbeddedWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> openUri(
    BuildContext context,
    Uri uri, {
    bool preferInAppWebView = true,
    required Future<void> Function(BuildContext context, Uri uri)
        inAppWebViewBuilder,
  }) async {
    if (!AiPromptBuilder.isAllowedWebUri(uri)) {
      return;
    }

    if (preferInAppWebView && _supportsEmbeddedWebView) {
      await inAppWebViewBuilder(context, uri);
      return;
    }

    await launchUrl(
      uri,
      mode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
    );
  }

  @override
  Future<void> shareText({required String text, required String subject}) async {
    await Share.share(text, subject: subject);
  }
}
