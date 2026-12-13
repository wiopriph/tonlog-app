const attachmentsBucket = 'attachments';
const maxAttachments = 10;
const maxAttachmentBytes = 10 * 1024 * 1024;

/// The longest side and the JPEG quality a photo is saved with before upload.
const maxImageSide = 2000;
const jpegQuality = 82;

/// What the storage accepts, with the extension a stored file gets.
const storedTypes = {'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp', 'application/pdf': 'pdf'};

const _typesByExtension = {'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp', 'pdf': 'application/pdf'};

class Attachment {
  const Attachment({required this.id, required this.storagePath, required this.fileName, required this.contentType, this.sizeBytes = 0});

  factory Attachment.fromRow(Map<String, dynamic> row) {
    return Attachment(
      id: row['id'] as String,
      storagePath: row['storage_path'] as String,
      fileName: row['file_name'] as String? ?? '',
      contentType: row['content_type'] as String? ?? '',
      sizeBytes: (row['size_bytes'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String storagePath;
  final String fileName;
  final String contentType;
  final int sizeBytes;

  bool get isImage => contentType.startsWith('image/');
}

enum AttachmentParentKind { expense, repair, order }

/// The record a file belongs to: exactly one of an expense, a repair or an order.
class AttachmentParent {
  const AttachmentParent.expense(this.id) : kind = AttachmentParentKind.expense;
  const AttachmentParent.repair(this.id) : kind = AttachmentParentKind.repair;
  const AttachmentParent.order(this.id) : kind = AttachmentParentKind.order;

  final AttachmentParentKind kind;
  final String id;

  String get column => switch (kind) {
    AttachmentParentKind.expense => 'expense_id',
    AttachmentParentKind.repair => 'repair_id',
    AttachmentParentKind.order => 'order_id',
  };
}

/// The content type by the file name; null for a file the storage does not accept.
String? contentTypeOf(String fileName) {
  final dot = fileName.lastIndexOf('.');
  return dot < 0 ? null : _typesByExtension[fileName.substring(dot + 1).toLowerCase()];
}

enum AttachmentProblem { badType, tooLarge }

/// Null when the file can be attached.
AttachmentProblem? attachmentProblem({required String fileName, required int sizeBytes}) {
  if (contentTypeOf(fileName) == null) {
    return AttachmentProblem.badType;
  }
  return sizeBytes > maxAttachmentBytes ? AttachmentProblem.tooLarge : null;
}

/// '{company}/{expense, repair or order}/{random id}.{extension}': the database opens only the folder of the user's company.
String storagePathFor({required String companyId, required String parentId, required String randomId, required String contentType}) {
  return '$companyId/$parentId/$randomId.${storedTypes[contentType]}';
}

/// The name kept in the database: at most 200 characters, never empty.
String storedFileName(String fileName, String contentType) {
  final cut = fileName.length > 200 ? fileName.substring(0, 200) : fileName;
  return cut.isEmpty ? 'file.${storedTypes[contentType]}' : cut;
}
