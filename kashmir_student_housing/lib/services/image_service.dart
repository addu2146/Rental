import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../repositories/storage_repository.dart';

class ImageService {
  ImageService(this._storageRepository);

  final StorageRepository _storageRepository;

  Future<List<String>> uploadPropertyImages({
    required List<XFile> images,
    required String propertyId,
  }) async {
    final urls = <String>[];

    for (var i = 0; i < images.length; i++) {
      final compressed = await FlutterImageCompress.compressWithFile(
        images[i].path,
        quality: 82,
        minHeight: 1080,
        minWidth: 1920,
        format: CompressFormat.webp,
      );

      if (compressed == null) {
        throw Exception('Failed to compress image at index $i');
      }

      final path = '$propertyId/${DateTime.now().millisecondsSinceEpoch}_$i.webp';
      final url = await _storageRepository.uploadBinary(
        bucket: 'property-images',
        path: path,
        bytes: Uint8List.fromList(compressed),
        contentType: 'image/webp',
      );

      urls.add(url);
    }

    return urls;
  }

  Future<String> uploadOwnerVerificationDoc({
    required XFile image,
    required String userId,
  }) async {
    final bytes = await image.readAsBytes();
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';

    return _storageRepository.uploadBinary(
      bucket: 'owner-documents',
      path: path,
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }
}
