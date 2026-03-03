import 'dart:typed_data';

import '../entities/config.dart';
import '../entities/subscription.dart';

abstract class ConfigRepository {
  Future<Config?> getConfig();
  Future<bool> updateConfig(Config config);
  
  // Subscription methods
  Future<List<SubscriptionModel>> getSubscriptions();
  Future<SubscriptionModel?> getSubscription(int id);
  Future<Uint8List?> downloadInvoice(int id);

  
  // Subscription history
  Future<List<SubscriptionModel>> getSubscriptionHistory();
}
