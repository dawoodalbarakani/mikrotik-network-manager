import '../../../routers/domain/entities/router_profile.dart';
import '../entities/ppp_subscriber.dart';

abstract interface class SubscriberRepository {
  Future<List<PppSubscriber>> fetch(RouterProfile router);

  Future<void> create(RouterProfile router, PppSubscriberDraft draft);

  Future<void> update(
    RouterProfile router,
    String id,
    PppSubscriberDraft draft,
  );

  Future<void> setDisabled(RouterProfile router, String id, bool disabled);

  Future<void> delete(RouterProfile router, String id);
}
