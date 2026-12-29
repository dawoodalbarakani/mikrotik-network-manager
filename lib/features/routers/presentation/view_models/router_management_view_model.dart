import 'package:flutter/foundation.dart';

import '../../domain/entities/router_profile.dart';
import '../../domain/repositories/router_repository.dart';

@immutable
class RouterManagementState {
  const RouterManagementState({
    this.routers = const [],
    this.isLoading = false,
    this.hasError = false,
  });

  final List<RouterProfile> routers;
  final bool isLoading;
  final bool hasError;
}

class RouterManagementViewModel extends ChangeNotifier {
  RouterManagementViewModel(this._repository);

  final RouterRepository _repository;
  RouterManagementState _state = const RouterManagementState();

  RouterManagementState get state => _state;

  Future<void> loadRouters() async {
    _state = RouterManagementState(
      routers: _state.routers,
      isLoading: true,
    );
    notifyListeners();

    try {
      final routers = await _repository.getAll();
      _state = RouterManagementState(routers: List.unmodifiable(routers));
    } catch (_) {
      _state = RouterManagementState(
        routers: _state.routers,
        hasError: true,
      );
    }
    notifyListeners();
  }

  Future<void> addRouter({
    required String name,
    required String address,
    required String apiPort,
    required String username,
  }) async {
    final normalizedName = name.trim();
    final normalizedAddress = address.trim();
    final normalizedUsername = username.trim();
    final port = int.tryParse(apiPort.trim());

    if (normalizedName.isEmpty ||
        normalizedAddress.isEmpty ||
        normalizedUsername.isEmpty) {
      throw const FormatException('Required router details are missing.');
    }
    if (port == null || port < 1 || port > 65535) {
      throw const FormatException('API port must be between 1 and 65535.');
    }

    final router = RouterProfile(
      name: normalizedName,
      address: normalizedAddress,
      apiPort: port,
      username: normalizedUsername,
    );

    try {
      final savedRouter = await _repository.add(router);
      _state = RouterManagementState(
        routers: List.unmodifiable([..._state.routers, savedRouter]),
      );
      notifyListeners();
    } on DuplicateRouterException {
      throw const FormatException(
        'A router with this address and API port already exists.',
      );
    }
  }
}
