import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/attachments.dart';
import '../l10n/l10n.dart';
import '../logic/attachments.dart';
import '../logic/errors.dart';
import '../theme/paper.dart';
import 'basics.dart';

String attachmentProblemText(AppLocalizations texts, AttachmentProblem problem) {
  return switch (problem) {
    AttachmentProblem.badType => texts.attachmentsBadType,
    AttachmentProblem.tooLarge => texts.attachmentsTooLarge,
  };
}

String _uploadErrorText(AppLocalizations texts, Object error) {
  return error is AttachmentProblem ? attachmentProblemText(texts, error) : errorText(texts, error);
}

/// Takes one photo with the camera. Null when the person backed out or the photo could not be read.
Future<PickedFile?> takePhoto(BuildContext context, WidgetRef ref) async {
  final files = await _pickFrom(context, ref, FileSource.camera, limit: 1);
  return files.isEmpty ? null : files.first;
}

/// Asks where to take files from (camera, photos, PDF) and returns the ones that can be attached.
Future<List<PickedFile>> pickAttachments(BuildContext context, WidgetRef ref, {required int limit}) async {
  final texts = context.texts;
  final source = await showPaperSheet<FileSource>(
    context,
    title: texts.attachmentsAdd,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: 8 + MediaQuery.viewPaddingOf(sheetContext).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (source, icon, label) in [
            (FileSource.camera, LucideIcons.camera, texts.appFilesCamera),
            (FileSource.photos, LucideIcons.image, texts.appFilesPhotos),
            (FileSource.pdf, LucideIcons.fileText, texts.appFilesPdf),
          ])
            Tap(
              onTap: () => Navigator.of(sheetContext).pop(source),
              child: SizedBox(
                height: PaperSize.row,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: sheetContext.colors.muted),
                      const SizedBox(width: 12),
                      Expanded(child: Text(label, style: sheetContext.text.value)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) {
    return const [];
  }
  return _pickFrom(context, ref, source, limit: limit);
}

Future<List<PickedFile>> _pickFrom(BuildContext context, WidgetRef ref, FileSource source, {required int limit}) async {
  final texts = context.texts;
  List<PickedFile> picked;
  try {
    picked = await ref.read(filePickingProvider).pick(source, limit: limit);
  } on PlatformException {
    if (context.mounted) {
      showPaperMessage(context, texts.attachmentsCannotRead, isError: true);
    }
    return const [];
  }
  final accepted = <PickedFile>[];
  for (final file in picked) {
    if (!context.mounted) {
      break;
    }
    if (accepted.length >= limit) {
      showPaperMessage(context, texts.errorsTooManyAttachments, isError: true);
      break;
    }
    final problem = attachmentProblem(fileName: file.name, sizeBytes: file.bytes.length);
    if (problem != null) {
      showPaperMessage(context, attachmentProblemText(texts, problem), isError: true);
      continue;
    }
    accepted.add(file);
  }
  return accepted;
}

/// The white block "Photos and files" of a form or a card.
class AttachmentsBlock extends StatelessWidget {
  const AttachmentsBlock({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PaperBlock(
      padding: const EdgeInsets.all(12),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.texts.attachmentsTitle, style: context.text.label.copyWith(color: context.colors.muted)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ],
    );
  }
}

class _AddFilesButton extends StatelessWidget {
  const _AddFilesButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SmallButton(label: context.texts.attachmentsAdd, icon: LucideIcons.paperclip, onPressed: onPressed),
    );
  }
}

class _HelpLine extends StatelessWidget {
  const _HelpLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(context.texts.attachmentsHelp, style: context.text.note.copyWith(color: context.colors.muted)),
    );
  }
}

/// Files chosen for a record that is not saved yet: they are uploaded right after the save.
class PendingFileList extends ConsumerWidget {
  const PendingFileList({super.key, required this.files, required this.onChanged});

  final List<PickedFile> files;
  final ValueChanged<List<PickedFile>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final texts = context.texts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (files.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PaperBlock(
              children: [
                for (final file in files)
                  SizedBox(
                    height: PaperSize.minTap,
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        if (file.isPdf)
                          Icon(LucideIcons.fileText, size: 16, color: colors.muted)
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(file.bytes, width: 28, height: 28, fit: BoxFit.cover, cacheWidth: 84, gaplessPlayback: true),
                          ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.label)),
                        Tap(
                          onTap: () => onChanged([
                            for (final other in files)
                              if (!identical(other, file)) other,
                          ]),
                          label: texts.attachmentsRemove,
                          child: Icon(LucideIcons.x, size: 20, color: colors.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (files.length < maxAttachments)
          _AddFilesButton(
            onPressed: () async {
              final added = await pickAttachments(context, ref, limit: maxAttachments - files.length);
              if (added.isNotEmpty) {
                onChanged([...files, ...added]);
              }
            },
          ),
        const _HelpLine(),
      ],
    );
  }
}

/// Files of a saved expense, repair or order: each picked file is uploaded at once.
class AttachmentList extends ConsumerStatefulWidget {
  const AttachmentList({super.key, required this.parent});

  final AttachmentParent parent;

  @override
  ConsumerState<AttachmentList> createState() => _AttachmentListState();
}

class _AttachmentListState extends ConsumerState<AttachmentList> {
  List<Attachment> _attachments = const [];
  Map<String, String> _links = const {};
  int _uploadingCount = 0;

  bool get _canAdd => _attachments.length + _uploadingCount < maxAttachments;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _showError(Object error) {
    if (mounted) {
      showPaperMessage(context, _uploadErrorText(context.texts, error), isError: true);
    }
  }

  Future<void> _load() async {
    final data = ref.read(attachmentsDataProvider);
    try {
      final attachments = await data.list(widget.parent);
      final links = await data.signedLinks(attachments);
      if (mounted) {
        setState(() {
          _attachments = attachments;
          _links = links;
        });
      }
    } on Object catch (error) {
      _showError(error);
    }
  }

  Future<void> _add() async {
    final data = ref.read(attachmentsDataProvider);
    final files = await pickAttachments(context, ref, limit: maxAttachments - _attachments.length - _uploadingCount);
    for (final file in files) {
      if (!mounted) {
        return;
      }
      setState(() => _uploadingCount += 1);
      try {
        final attachment = await data.upload(file, widget.parent);
        final added = await data.signedLinks([attachment]);
        if (mounted) {
          setState(() {
            _attachments = [..._attachments, attachment];
            _links = {..._links, ...added};
          });
        }
      } on Object catch (error) {
        _showError(error);
      }
      if (mounted) {
        setState(() => _uploadingCount -= 1);
      }
    }
  }

  Future<void> _open(Attachment attachment) async {
    final link = _links[attachment.storagePath];
    if (link != null) {
      await launchUrl(Uri.parse(link), mode: LaunchMode.inAppBrowserView);
    }
  }

  Future<void> _confirmRemove(Attachment attachment) async {
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.attachmentsRemoveTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(attachment.fileName, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
            ),
            Row(
              children: [
                Expanded(child: SecondaryButton(label: texts.commonCancel, onPressed: () => Navigator.of(sheetContext).pop(false))),
                const SizedBox(width: 8),
                Expanded(child: DangerButton(label: texts.commonDelete, onPressed: () => Navigator.of(sheetContext).pop(true))),
              ],
            ),
          ],
        ),
      ),
    );
    if (isConfirmed != true) {
      return;
    }
    try {
      await ref.read(attachmentsDataProvider).remove(attachment);
      if (mounted) {
        setState(() => _attachments = [
          for (final other in _attachments)
            if (other.id != attachment.id) other,
        ]);
      }
    } on Object catch (error) {
      _showError(error);
    }
  }

  Widget _tile(Attachment attachment) {
    final colors = context.colors;
    final link = _links[attachment.storagePath];
    final radius = BorderRadius.circular(PaperSize.fieldRadius);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                button: true,
                label: attachment.fileName,
                child: GestureDetector(
                  onTap: () => _open(attachment),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: colors.paper, border: Border.all(color: colors.line), borderRadius: radius),
                    child: attachment.isImage && link != null
                        ? Image.network(
                            link,
                            fit: BoxFit.cover,
                            cacheWidth: 360,
                            errorBuilder: (_, _, _) => Icon(LucideIcons.image, size: 32, color: colors.muted),
                          )
                        : Icon(LucideIcons.fileText, size: 32, color: colors.muted),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Tap(
                  onTap: () => _confirmRemove(attachment),
                  label: context.texts.attachmentsRemove,
                  minSize: 36,
                  radius: 18,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
                    child: Icon(LucideIcons.x, size: 14, color: colors.card),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(attachment.fileName, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.caption.copyWith(color: colors.muted)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tiles = [
      for (final attachment in _attachments) _tile(attachment),
      for (var index = 0; index < _uploadingCount; index++)
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(PaperSize.fieldRadius)),
            child: Center(child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2, color: colors.muted))),
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final width = (constraints.maxWidth - gap * 2) / 3;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [for (final tile in tiles) SizedBox(width: width, child: tile)],
                );
              },
            ),
          ),
        if (_canAdd) _AddFilesButton(onPressed: _add),
        const _HelpLine(),
      ],
    );
  }
}
