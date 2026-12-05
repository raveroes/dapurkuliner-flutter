import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  static const String _bucketName = 'dapur-kuliner-images';

  Future<String> uploadImage({
    required XFile file,
    required String folder,
  }) async {
    final Uint8List bytes = await file.readAsBytes();
    final isPng = file.name.toLowerCase().endsWith('.png');
    final ext = isPng ? 'png' : 'jpg';
    final mimeType = isPng ? 'image/png' : 'image/jpeg';
    final path = '$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';

    final storage = Supabase.instance.client.storage.from(_bucketName);
    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: mimeType, upsert: true),
    );

    return storage.getPublicUrl(path);
  }
}
