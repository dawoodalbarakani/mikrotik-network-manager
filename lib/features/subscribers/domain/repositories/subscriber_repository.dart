import '../../../routers/domain/entities/router_profile.dart';
import '../entities/ppp_subscriber.dart';

abstract interface class SubscriberRepository {
  Future<List<PppSubscriber>> fetch(RouterProfile router);

  Future<void> create(RouterProfile router, PppSubscriberDraft draft);

  Future<void> update(
    RouterProfile router, {
    required String id,
    required PppSubscriberDraft draft,
  });

  Future<void> setDisabled(
    RouterProfile router, {
    required String id,
    required bool disabled,
  });

  Future<void> delete(RouterProfile router, {required String id});
}
