import 'package:flutter/foundation.dart';

import '../../../routers/domain/entities/router_profile.dart';
import '../../../routers/domain/repositories/router_repository.dart';
import '../../domain/entities/network_interface.dart';
import '../../domain/repositories/network_interface_repository.dart';

@immutable
class NetworkInterfacesState {
  const NetworkInterfacesState({
    this.routers = const [],
    this.selectedRouterId,
    this.interfaces = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.lastUpdated,
  });

  final List<RouterProfile> routers;
  final int? selectedRouterId;
  final List<NetworkInterface> interfaces;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final DateTime? lastUpdated;

  RouterProfile? get selectedRouter {
    for (final router in routers) {
      if (router.id == selectedRouterId) return router;
    }
    return null;
  }
}

class NetworkInterfacesViewModel extends ChangeNotifier {
  NetworkInterfacesViewModel(this._routers, this._interfaces);
  final RouterRepository _routers;
  final NetworkInterfaceRepository _interfaces;
  NetworkInterfacesState _state = const NetworkInterfacesState();
  int _generation = 0;
  bool _disposed = false;
  NetworkInterfacesState get state => _state;

  Future<void> load() async {
    final generation = ++_generation;
    _state = NetworkInterfacesState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      interfaces: _state.interfaces,
      isLoading: true,
    );
    _notify();
    try {
      final routers = await _routers.getAll();
      if (generation != _generation) return;
      final selected = routers.any((r) => r.id == _state.selectedRouterId)
          ? _state.selectedRouterId
          : routers.isEmpty
          ? null
          : routers.first.id;
      _state = NetworkInterfacesState(
        routers: List.unmodifiable(routers),
        selectedRouterId: selected,
        isRefreshing: selected != null,
      );
      _notify();
      if (selected != null) {
        await _fetch(routers.firstWhere((r) => r.id == selected), generation);
      }
    } catch (error) {
      if (generation != _generation) return;
      _state = NetworkInterfacesState(
        routers: _state.routers,
        selectedRouterId: _state.selectedRouterId,
        errorMessage: error.toString(),
      );
      _notify();
    }
  }

  Future<void> refresh() async {
    final router = _state.selectedRouter;
    if (router == null || _state.isRefreshing) return;
    final generation = ++_generation;
    _state = NetworkInterfacesState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      interfaces: _state.interfaces,
      isRefreshing: true,
      lastUpdated: _state.lastUpdated,
    );
    _notify();
    await _fetch(router, generation);
  }

  Future<void> selectRouter(int? id) async {
    if (id == null ||
        id == _state.selectedRouterId ||
        !_state.routers.any((r) => r.id == id)) {
      return;
    }
    final router = _state.routers.firstWhere((r) => r.id == id);
    final generation = ++_generation;
    _state = NetworkInterfacesState(
      routers: _state.routers,
      selectedRouterId: id,
      isRefreshing: true,
    );
    _notify();
    await _fetch(router, generation);
  }

  Future<void> _fetch(RouterProfile router, int generation) async {
    try {
      final values = await _interfaces.fetch(router);
      if (generation != _generation) return;
      _state = NetworkInterfacesState(
        routers: _state.routers,
        selectedRouterId: router.id,
        interfaces: values,
        lastUpdated: DateTime.now(),
      );
    } catch (error) {
      if (generation != _generation) return;
      _state = NetworkInterfacesState(
        routers: _state.routers,
        selectedRouterId: router.id,
        interfaces: _state.interfaces,
        lastUpdated: _state.lastUpdated,
        errorMessage: error.toString(),
      );
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
