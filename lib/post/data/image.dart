import 'dart:async';

import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

enum PostImageSize { preview, sample, file }

/// Warms the disk cache for the next image after paging settles.
class PostImagePrefetch {
  final Debouncer _debounce = Debouncer(
    delay: const Duration(milliseconds: 200),
  );
  bool _fetching = false;

  void next({
    required BuildContext context,
    required int index,
    required List<Post> posts,
    bool preferPreview = false,
  }) {
    final post = posts.elementAtOrNull(index + 1);
    if (post == null || post.type != PostType.image || post.file == null) {
      _debounce.dispose();
      return;
    }

    final preferred = preferPreview ? post.preview : post.sample;
    final fallback = preferPreview ? post.sample : post.preview;
    final url = preferred != null && preferred != post.file
        ? preferred
        : fallback;
    if (url == null || url == post.file) {
      _debounce.dispose();
      return;
    }

    _debounce(() {
      if (_fetching ||
          !context.mounted ||
          ModalRoute.isCurrentOf(context) == false) {
        return;
      }
      unawaited(_fetch(context.read<BaseCacheManager>(), url));
    });
  }

  Future<void> _fetch(BaseCacheManager manager, String url) async {
    _fetching = true;
    try {
      await manager.getSingleFile(url);
    } on Object {
      // The visible image can retry when the user opens it.
    } finally {
      _fetching = false;
    }
  }

  void dispose() => _debounce.dispose();
}
