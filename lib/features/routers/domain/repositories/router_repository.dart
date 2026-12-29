import '../entities/router_profile.dart';

abstract interface class RouterRepository {
  Future<List<RouterProfile>> getAll();

  Future<RouterProfile> add(RouterProfile router);

  Future<void> remove(int id);
}

class DuplicateRouterException implements Exception {
  const DuplicateRouterException();
}
