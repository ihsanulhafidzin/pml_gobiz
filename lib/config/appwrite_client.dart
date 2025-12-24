import 'package:appwrite/appwrite.dart';
import 'app_constants.dart';

class AppwriteClientConfig {
  static final Client client = Client()
    ..setEndpoint(AppConstants.endpoint)
    ..setProject(AppConstants.projectId);

  static final Account account = Account(client);
  static final Databases database = Databases(client); // ⬅️ SINGULAR
  static final Storage storage = Storage(client);
  static final Functions functions = Functions(client);
}
