import 'package:flutter/foundation.dart';

import '../../domain/entities/router_profile.dart';
import '../../domain/repositories/router_connection_tester.dart';
import '../../domain/repositories/router_credential_store.dart';
import '../../domain/repositories/router_repository.dart';

@immutable
class RouterManagementState {
  const RouterManagementState({
    this.routers = const [],
    this.isLoading = false,
    this.hasError = false,
    this.connectingRouterId,
    this.connectionResults = const {},
    this.failedRouterId,
  });

  final List<RouterProfile> routers;
  final bool isLoading;
  final bool hasError;
  final int? connectingRouterId;
  final Map<int, RouterConnectionInfo> connectionResults;
  final int? failedRouterId;
}

class RouterManagementViewModel extends ChangeNotifier {
  RouterManagementViewModel(
    this._repository,
    this._credentialStore, {
    RouterConnectionTester? connectionTester,
  }) : _connectionTester = connectionTester;

  final RouterRepository _repository;
  final RouterCredentialStore _credentialStore;
  final RouterConnectionTester? _connectionTester;
  RouterManagementState _state = const RouterManagementState();

  RouterManagementState get state => _state;

  Future<void> loadRouters() async {
    _state = RouterManagementState(routers: _state.routers, isLoading: true);
    notifyListeners();
    try {
      final routers = await _repository.getAll();
      _state = RouterManagementState(routers: List.unmodifiable(routers));
    } catch (_) {
      _state = RouterManagementState(routers: _state.routers, hasError: true);
    }
    notifyListeners();
  }

  Future<void> addRouter({
    required String name,
    required String address,
    required String apiPort,
    required String username,
    required String password,
    bool useTls = false,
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
        useTls: useTls,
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
      connectionResults: _state.connectionResults,
    );
    notifyListeners();
  }

  Future<RouterConnectionInfo> testConnection(RouterProfile router) async {
    final tester = _connectionTester;
    final routerId = router.id;
    if (tester == null || routerId == null) {
      throw StateError('Router connection testing is not configured.');
    }
    final previousResults = Map<int, RouterConnectionInfo>.of(
      _state.connectionResults,
    )..remove(routerId);
    _state = RouterManagementState(
      routers: _state.routers,
      isLoading: _state.isLoading,
      hasError: _state.hasError,
      connectingRouterId: routerId,
      connectionResults: Map.unmodifiable(previousResults),
    );
    notifyListeners();
    try {
      final password = await _credentialStore.readPassword(routerId: routerId);
      if (password == null) {
        throw StateError('Router password is missing from secure storage.');
      }
      final result = await tester.test(router, password);
      _state = RouterManagementState(
        routers: _state.routers,
        isLoading: _state.isLoading,
        connectionResults: Map.unmodifiable({
          ..._state.connectionResults,
          routerId: result,
        }),
      );
      return result;
    } catch (_) {
      _state = RouterManagementState(
        routers: _state.routers,
        isLoading: _state.isLoading,
        connectionResults: _state.connectionResults,
        failedRouterId: routerId,
      );
      rethrow;
    } finally {
      notifyListeners();
    }
  }
}

class RouterCredentialRollbackException implements Exception {
  const RouterCredentialRollbackException();
}
