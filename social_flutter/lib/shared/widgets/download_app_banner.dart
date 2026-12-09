// shared/widgets/download_app_banner.dart — the web app's nudge toward the
// phone app, above the tabs (the shell shows it on the web build only).
//
// Download always has somewhere to go: the visitor's own store once the server
// says it is live, otherwise the homepage's download section — the same rule as
// every download button on the site (core/api/store_links.dart).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ntripi/core/api/store_links.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class DownloadAppBanner extends ConsumerWidget {
  final VoidCallback onDismiss;
  const DownloadAppBanner({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    // On the web this is the browser's system: an iPad's Safari, which reports
    // a Mac, still counts as iOS (the engine reads its touch points).
    final download = downloadUrlFor(
      defaultTargetPlatform,
      ref.watch(storeLinksProvider),
    );
    // onPrimary, not white — dark mode lightens the green fill
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return ColoredBox(
      color: nt.forest,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.smartphone, color: onPrimary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.downloadBanner,
                  style: TextStyle(color: onPrimary, fontSize: 13, height: 1.4),
                ),
              ),
              TextButton(
                key: const Key('downloadBanner.download'),
                onPressed:
                    () => launchUrl(
                      download,
                      mode: LaunchMode.externalApplication,
                    ),
                style: TextButton.styleFrom(
                  foregroundColor: onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l10n.downloadBannerButton),
              ),
              IconButton(
                key: const Key('downloadBanner.dismiss'),
                icon: Icon(Icons.close, color: onPrimary, size: 18),
                onPressed: onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: l10n.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
