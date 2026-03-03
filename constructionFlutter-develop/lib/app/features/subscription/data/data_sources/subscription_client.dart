import '../models/subscription_model.dart';

abstract class SubscriptionDataSource {
  Future<List<SubscriptionModel?>?> getSubscriptionsByProjectId(int idProject, int organizationId);
  Future<List<SubscriptionModel?>?> getSubscriptionsByUserId(int userId, int organizationId);
  Future<Map<String, dynamic>> paidSubscription(int idSubscription, String konnectIdPaiment , List<int> userIds);
  Future<Map<String, dynamic>> downloadInvoice(int idSubscription);
}
