import '../entities/router_profile.dart';

abstract interface class RouterRepository {
  Future<List<RouterProfile>> getAll();

  Future<RouterProfile> add(RouterProfile router);
}

class DuplicateRouterException implements Exception {
  const DuplicateRouterException();
}
