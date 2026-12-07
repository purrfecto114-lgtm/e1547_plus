import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter/material.dart';

class FileDisplay extends StatelessWidget {
  const FileDisplay({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            AppLocalizations.of(context).detailFile,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: TagGesture(
                  tag: 'rating:${post.rating.name}',
                  child: _fileInfoText(
                    localizedRatingName(context, post.rating),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _fileInfoText(
                '${post.width} × ${post.height}',
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _fileInfoText(
                  localizedDateTime(context, post.createdAt.toLocal()),
                ),
              ),
              const SizedBox(width: 12),
              _fileInfoText(
                formatByteSize(post.size),
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (post.updatedAt != null)
                Expanded(
                  child: _fileInfoText(
                    localizedDateTime(context, post.updatedAt!.toLocal()),
                  ),
                ),
              const SizedBox(width: 12),
              TagGesture(
                tag: 'type:${post.ext}',
                child: _fileInfoText(post.ext, textAlign: TextAlign.end),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}

/// Keeps metadata rows inside the narrow detail layout while preserving the
/// complete value for long-press/hover inspection.
Widget _fileInfoText(String value, {TextAlign textAlign = TextAlign.start}) =>
    Tooltip(
      message: value,
      child: Text(
        value,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
