import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/subscription_client_impl.dart';
import '../models/subscription_model.dart';
import 'subscription.dart';

class SubscriptionRepoImpl implements  SubscriptionRepository {
  NetworkInfo networkInfo;
  SubscriptionDataSourceImpl subscriptionDataSource;

  SubscriptionRepoImpl({
    required this.networkInfo,
    required this.subscriptionDataSource,
  });


  @override
  Future<Either<Failure, List<SubscriptionModel>?>> getSubscriptionsByProjectId(int idProject,int organizationId) => FailureHelper.instance(
    method: () async => await subscriptionDataSource.getSubscriptionsByProjectId(idProject,organizationId),
    networkInfo: networkInfo,
  );
  
  @override
  Future<Either<Failure, List<SubscriptionModel>?>> getSubscriptionsByUserId(int userId,int  organizationId) => FailureHelper.instance(
    method: () async => await subscriptionDataSource.getSubscriptionsByUserId(userId,organizationId),
    networkInfo: networkInfo,
  );
  @override
  Future<Either<Failure, Map<String, dynamic>>>  paidSubscription(int idSubscription,String konnectIdPaiment ,List<int> userIds) => FailureHelper.instance(
    method: () async => await subscriptionDataSource.paidSubscription(idSubscription,konnectIdPaiment , userIds),
    networkInfo: networkInfo,
  );
  @override
  Future<Either<Failure, Map<String, dynamic>>>  downloadInvoice(int idSubscription) => FailureHelper.instance(
    method: () async => await subscriptionDataSource.downloadInvoice(idSubscription),
    networkInfo: networkInfo,
  );

}
