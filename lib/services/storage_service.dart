import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

enum StorageAssetCategory {
  logo,
  prize,
  banner,
  decoration,
}

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage() async {
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 88,
    );
  }

  String _folderForCategory(StorageAssetCategory category, {String? itemId}) {
    switch (category) {
      case StorageAssetCategory.logo:
        return 'branding/logo';
      case StorageAssetCategory.prize:
        return 'prizes/${itemId ?? 'general'}';
      case StorageAssetCategory.banner:
        return 'banners';
      case StorageAssetCategory.decoration:
        return 'decorations';
    }
  }

  String _inferContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  /// Uploads an image to Firebase Storage, optionally deleting the previous URL first.
  Future<String> uploadOrReplaceImage({
    required StorageAssetCategory category,
    required XFile file,
    String? itemId,
    String? previousUrl,
  }) async {
    final Uint8List bytes = await file.readAsBytes();
    final folder = _folderForCategory(category, itemId: itemId);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedName =
        file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final ref = _storage.ref().child('$folder/${timestamp}_$sanitizedName');

    final metadata = SettableMetadata(
      contentType: file.mimeType ?? _inferContentType(file.name),
      cacheControl: 'public,max-age=86400',
    );

    await ref.putData(bytes, metadata);
    final downloadUrl = await ref.getDownloadURL();

    if (previousUrl != null && previousUrl.trim().isNotEmpty) {
      await deleteImageByUrl(previousUrl);
    }

    return downloadUrl;
  }

  /// Uploads raw bytes (e.g. bundled PNG asset) into Firebase Storage.
  Future<String> uploadBytes({
    required StorageAssetCategory category,
    required Uint8List bytes,
    required String fileName,
    String? itemId,
  }) async {
    final folder = _folderForCategory(category, itemId: itemId);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedName =
        fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final ref = _storage.ref().child('$folder/${timestamp}_$sanitizedName');

    final metadata = SettableMetadata(
      contentType: _inferContentType(fileName),
      cacheControl: 'public,max-age=86400',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  /// Deletes an image from Firebase Storage by its download URL or gs:// path.
  Future<void> deleteImageByUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    try {
      final ref = _storage.refFromURL(trimmed);
      await ref.delete();
    } catch (_) {
      // Ignore if already deleted or external non-Storage URL
    }
  }
}
