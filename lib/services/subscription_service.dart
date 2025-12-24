import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';

class SubscriptionService {
  SubscriptionService._();
  static final instance = SubscriptionService._();

  final Client client = Client()
    ..setEndpoint(
      "https://fra.cloud.appwrite.io/v1",
    ) // Ganti sesuai endpoint kamu
    ..setProject("6926d132003ba97c7266"); // Ganti dengan Project ID kamu

  late final Databases databases = Databases(client);

  final String databaseId = "6926d144001b19890cfe";
  final String collectionId = "6938f22d00129b74b343";

  Future<Document> addSubscription({
    required String name,
    required int price,
    required int duration,
    required int maxTenant,
    String? description,
  }) async {
    return await databases.createDocument(
      databaseId: databaseId,
      collectionId: collectionId,
      documentId: ID.unique(),
      data: {
        "name": name,
        "price": price,
        "duration": duration,
        "description": description ?? "",
        "maxTenant": maxTenant,
        "isActive": true,
      },
    );
  }
}
