import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads [.env] when bundled as a Flutter asset (web/desktop).
/// Missing .env is tolerated in local-first builds.
Future<void> loadAppEnv() async {
  try {
    await dotenv.load();
  } catch (error) {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      debugPrint(
        'Warning: .env could not be loaded ($error). '
        'Continuing with default local configuration.',
      );
    }
  }
}

bool get isEnvLoaded => dotenv.isInitialized;
