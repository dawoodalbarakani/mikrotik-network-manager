import '../../../routers/domain/entities/router_profile.dart';
import '../entities/ppp_subscriber.dart';

abstract interface class SubscriberRepository {
  Future<List<PppSubscriber>> fetch(RouterProfile router);
}
