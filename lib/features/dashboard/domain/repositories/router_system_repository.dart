import '../../../routers/domain/entities/router_profile.dart';
import '../entities/router_system_metrics.dart';

abstract interface class RouterSystemRepository {
  Future<RouterSystemMetrics> fetch(RouterProfile router);
}
