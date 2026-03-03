import 'dart:async';

import 'package:uni_links/uni_links.dart';

class DeepLinkHandler {
  // StreamSubscription for listening to deep link events
  static StreamSubscription? _subscription;

  /// Initialize the deep link listener
  static void initDeepLinkListener() {
    _subscription = uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        print('Received deep link: $uri');
        _handleDeepLink(uri);
      }
    }, onError: (err) {
      print('Deep link error: $err');
    });
  }

  /// Handle the incoming deep link
  static void _handleDeepLink( Uri uri) {
    // Example: Navigate based on the URI path
    if (uri.path == '/feature') {
      print('kdnkvdjnkvd');
    } else if (uri.path == '/settings') {
      print('kdnkvdjnkvd');
    } else {
      print('Unhandled deep link: ${uri.toString()}');
    }
  }

  /// Dispose the subscription when done
  static void dispose() {
    _subscription?.cancel();
  }
}
