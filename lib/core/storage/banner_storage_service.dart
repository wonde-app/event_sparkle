import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class BannerStorageService {
  BannerStorageService();

  Future<String> uploadEventBanner({
    required String eventId,
    required File imageFile,
  }) async {
    // Local-first build: keep a local file URI.
    return imageFile.uri.toString();
  }
}

final bannerStorageServiceProvider = Provider<BannerStorageService>((ref) {
  return BannerStorageService();
});
