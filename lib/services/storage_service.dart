import 'dart:io';
import 'package:appwrite/appwrite.dart';
import '../config/app_constants.dart';
import '../config/appwrite_client.dart';

class StorageService {
  Future<String> uploadImage(File image) async {
    try {
      final file = await AppwriteClientConfig.storage.createFile(
        bucketId: AppConstants.photo,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: image.path),
        permissions: [Permission.read(Role.any())],
      );

      final imageUrl =
          '${AppConstants.endpoint}/storage/buckets/${AppConstants.photo}/files/${file.$id}/view?project=${AppConstants.projectId}';

      return imageUrl;
    } on AppwriteException catch (e) {
      throw Exception('Failed to upload image: ${e.message}');
    }
  }
}
