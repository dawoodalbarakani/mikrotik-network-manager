import 'package:flutter/foundation.dart';

import '../../domain/entities/router_profile.dart';
import '../../domain/repositories/router_credential_store.dart';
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
  RouterManagementViewModel(this._repository, this._credentialStore);

  final RouterRepository _repository;
  final RouterCredentialStore _credentialStore;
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
    required String password,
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

    final savedRouter = await _repository.add(
      RouterProfile(
        name: normalizedName,
        address: normalizedAddress,
        apiPort: port,
        username: normalizedUsername,
      ),
    );
    final routerId = savedRouter.id;
    if (routerId == null) {
      throw StateError('The router repository did not return a persisted ID.');
    }

    try {
      await _credentialStore.writePassword(
        routerId: routerId,
        password: password,
      );
    } catch (error, stackTrace) {
      Object? rollbackFailure;
      try {
        await _credentialStore.deletePassword(routerId: routerId);
      } catch (failure) {
        rollbackFailure = failure;
      }
      try {
        await _repository.remove(routerId);
      } catch (failure) {
        rollbackFailure ??= failure;
      }
      if (rollbackFailure != null) {
        Error.throwWithStackTrace(
          const RouterCredentialRollbackException(),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }

    _state = RouterManagementState(
      routers: List.unmodifiable([..._state.routers, savedRouter]),
    );
    notifyListeners();
  }
}

class RouterCredentialRollbackException implements Exception {
  const RouterCredentialRollbackException();
}
