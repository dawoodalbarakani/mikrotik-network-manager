import 'package:flutter/foundation.dart';

import '../../../routers/domain/entities/router_profile.dart';
import '../../../routers/domain/repositories/router_repository.dart';
import '../../domain/entities/router_system_metrics.dart';
import '../../domain/repositories/router_system_repository.dart';

@immutable
class DashboardState {
  const DashboardState({
    this.routers = const [],
    this.selectedRouterId,
    this.metrics,
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.lastUpdated,
  });

  final List<RouterProfile> routers;
  final int? selectedRouterId;
  final RouterSystemMetrics? metrics;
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

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._routerRepository, this._systemRepository);

  final RouterRepository _routerRepository;
  final RouterSystemRepository _systemRepository;
  DashboardState _state = const DashboardState();
  int _requestGeneration = 0;
  bool _disposed = false;

  DashboardState get state => _state;

  Future<void> load() async {
    final generation = ++_requestGeneration;
    _state = DashboardState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      metrics: _state.metrics,
      isLoading: true,
    );
    _notify();
    try {
      final routers = await _routerRepository.getAll();
      if (generation != _requestGeneration) return;
      final selectedId =
          routers.any((router) => router.id == _state.selectedRouterId)
          ? _state.selectedRouterId
          : routers.isEmpty
          ? null
          : routers.first.id;
      _state = DashboardState(
        routers: List.unmodifiable(routers),
        selectedRouterId: selectedId,
        isLoading: false,
        isRefreshing: selectedId != null,
      );
      _notify();
      if (selectedId != null) await _fetchSelected(generation);
    } catch (error) {
      if (generation != _requestGeneration) return;
      _state = DashboardState(
        routers: _state.routers,
        selectedRouterId: _state.selectedRouterId,
        metrics: _state.metrics,
        errorMessage: error.toString(),
      );
      _notify();
    }
  }

  Future<void> refresh() async {
    final selected = _state.selectedRouter;
    if (selected == null || _state.isRefreshing) return;
    final generation = ++_requestGeneration;
    _state = DashboardState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      metrics: _state.metrics,
      isRefreshing: true,
      lastUpdated: _state.lastUpdated,
    );
    _notify();
    await _fetchRouter(selected, generation);
  }

  Future<void> selectRouter(int? routerId) async {
    if (routerId == null || routerId == _state.selectedRouterId) return;
    final exists = _state.routers.any((router) => router.id == routerId);
    if (!exists) return;
    final generation = ++_requestGeneration;
    _state = DashboardState(
      routers: _state.routers,
      selectedRouterId: routerId,
      isRefreshing: true,
    );
    _notify();
    await _fetchSelected(generation);
  }

  Future<void> _fetchSelected(int generation) async {
    final selected = _state.selectedRouter;
    if (selected == null) return;
    await _fetchRouter(selected, generation);
  }

  Future<void> _fetchRouter(RouterProfile router, int generation) async {
    try {
      final metrics = await _systemRepository.fetch(router);
      if (generation != _requestGeneration) return;
      _state = DashboardState(
        routers: _state.routers,
        selectedRouterId: router.id,
        metrics: metrics,
        lastUpdated: DateTime.now(),
      );
    } catch (error) {
      if (generation != _requestGeneration) return;
      _state = DashboardState(
        routers: _state.routers,
        selectedRouterId: router.id,
        metrics: _state.metrics,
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
    _requestGeneration++;
    super.dispose();
  }
}
