import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../logic/attachments.dart';
import 'account.dart';
import 'changes.dart';

const _linkSeconds = 60 * 60;

/// A photo or a PDF taken from the phone, ready for upload.
class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  bool get isPdf => contentTypeOf(name) == 'application/pdf';
}

enum FileSource { camera, photos, pdf }

/// A receipt photographed from the list waits here until the expense form picks it up.
class PendingReceipt extends Notifier<PickedFile?> {
  @override
  PickedFile? build() => null;

  void set(PickedFile? file) => state = file;

  PickedFile? take() {
    final file = state;
    state = null;
    return file;
  }
}

final pendingReceiptProvider = NotifierProvider<PendingReceipt, PickedFile?>(PendingReceipt.new);

final filePickingProvider = Provider<FilePicking>((ref) => FilePicking());

/// Takes files from the phone. Photos come already shrunk: the system saves them as JPEG no larger than 2000 px.
class FilePicking {
  final _images = ImagePicker();

  Future<List<PickedFile>> pick(FileSource source, {int limit = maxAttachments}) async {
    switch (source) {
      case FileSource.camera:
        final photo = await _images.pickImage(
          source: ImageSource.camera,
          maxWidth: maxImageSide.toDouble(),
          maxHeight: maxImageSide.toDouble(),
          imageQuality: jpegQuality,
        );
        return [if (photo != null) await _fromImage(photo)];
      case FileSource.photos:
        // The system picker refuses a limit below two, so one free place uses the single pick.
        if (limit < 2) {
          final photo = await _images.pickImage(
            source: ImageSource.gallery,
            maxWidth: maxImageSide.toDouble(),
            maxHeight: maxImageSide.toDouble(),
            imageQuality: jpegQuality,
          );
          return [if (photo != null) await _fromImage(photo)];
        }
        final photos = await _images.pickMultiImage(
          maxWidth: maxImageSide.toDouble(),
          maxHeight: maxImageSide.toDouble(),
          imageQuality: jpegQuality,
          limit: limit,
        );
        return [for (final photo in photos) await _fromImage(photo)];
      case FileSource.pdf:
        final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['pdf']);
        return [for (final file in files) PickedFile(name: file.name, bytes: await file.readAsBytes())];
    }
  }

  /// A photo taken before Android closed the app to free memory; null when there is none.
  Future<PickedFile?> lostPhoto() async {
    final response = await _images.retrieveLostData();
    final photo = response.file;
    return photo == null ? null : _fromImage(photo);
  }

  Future<PickedFile> _fromImage(XFile photo) async => PickedFile(name: photo.name, bytes: await photo.readAsBytes());
}

final attachmentsDataProvider = Provider<AttachmentsData>((ref) {
  return AttachmentsData(
    ref.watch(supabaseProvider),
    companyId: () => ref.read(accountProvider).value?.company?.id,
    onChanged: () => ref.read(dataChangesProvider.notifier).mark(),
  );
});

/// Files of expenses, repairs and orders in the closed storage, as useAttachments in the web cabinet.
class AttachmentsData {
  const AttachmentsData(this._client, {required this.companyId, required this.onChanged});

  final SupabaseClient _client;
  final String? Function() companyId;
  final void Function() onChanged;

  StorageFileApi get _bucket => _client.storage.from(attachmentsBucket);

  Future<List<Attachment>> list(AttachmentParent parent) async {
    final rows = await _client.from('attachments').select().eq(parent.column, parent.id).order('created_at', ascending: true);
    return rows.map(Attachment.fromRow).toList();
  }

  /// The file goes to storage first; the table row is written only after the upload succeeded.
  Future<Attachment> upload(PickedFile file, AttachmentParent parent) async {
    final company = companyId();
    final contentType = contentTypeOf(file.name);
    if (company == null) {
      throw const AuthException('not_authenticated');
    }
    if (contentType == null) {
      throw AttachmentProblem.badType;
    }
    if (file.bytes.length > maxAttachmentBytes) {
      throw AttachmentProblem.tooLarge;
    }
    final storagePath = storagePathFor(companyId: company, parentId: parent.id, randomId: const Uuid().v4(), contentType: contentType);
    await _bucket.uploadBinary(storagePath, file.bytes, fileOptions: FileOptions(contentType: contentType));
    try {
      final row = await _client
          .from('attachments')
          .insert({
            parent.column: parent.id,
            'storage_path': storagePath,
            'file_name': storedFileName(file.name, contentType),
            'content_type': contentType,
            'size_bytes': file.bytes.length,
          })
          .select()
          .single();
      onChanged();
      return Attachment.fromRow(row);
    } on Object {
      await _bucket.remove([storagePath]);
      rethrow;
    }
  }

  Future<void> remove(Attachment attachment) async {
    await _bucket.remove([attachment.storagePath]);
    await _client.from('attachments').delete().eq('id', attachment.id);
    onChanged();
  }

  /// Rows go away with their record; the stored files are removed separately, after the record is deleted.
  Future<void> removeStored(List<Attachment> attachments) async {
    if (attachments.isNotEmpty) {
      await _bucket.remove([for (final attachment in attachments) attachment.storagePath]);
    }
  }

  /// Links for one hour, by the stored path.
  Future<Map<String, String>> signedLinks(List<Attachment> attachments) async {
    if (attachments.isEmpty) {
      return const {};
    }
    final signed = await _bucket.createSignedUrlsResult([for (final attachment in attachments) attachment.storagePath], _linkSeconds);
    return {
      for (final item in signed)
        if (item is SignedUrlSuccess) item.path: item.signedUrl,
    };
  }
}
