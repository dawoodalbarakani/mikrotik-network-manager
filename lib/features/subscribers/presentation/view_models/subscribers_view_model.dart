import 'package:flutter/foundation.dart';

import '../../../routers/domain/entities/router_profile.dart';
import '../../../routers/domain/repositories/router_repository.dart';
import '../../domain/entities/ppp_subscriber.dart';
import '../../domain/repositories/subscriber_repository.dart';

@immutable
class SubscribersState {
  const SubscribersState({
    this.routers = const [],
    this.selectedRouterId,
    this.subscribers = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.lastUpdated,
  });

  final List<RouterProfile> routers;
  final int? selectedRouterId;
  final List<PppSubscriber> subscribers;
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

  int get activeSessionCount => subscribers.fold(
    0,
    (total, subscriber) => total + subscriber.activeSessions.length,
  );
}

class SubscribersViewModel extends ChangeNotifier {
  SubscribersViewModel(this._routers, this._subscribers);

  final RouterRepository _routers;
  final SubscriberRepository _subscribers;
  SubscribersState _state = const SubscribersState();
  int _generation = 0;
  bool _disposed = false;

  SubscribersState get state => _state;

  Future<void> load() async {
    final generation = ++_generation;
    _state = SubscribersState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      subscribers: _state.subscribers,
      isLoading: true,
    );
    _notify();
    try {
      final routers = await _routers.getAll();
      if (generation != _generation) return;
      final selected =
          routers.any((router) => router.id == _state.selectedRouterId)
          ? _state.selectedRouterId
          : routers.isEmpty
          ? null
          : routers.first.id;
      _state = SubscribersState(
        routers: List.unmodifiable(routers),
        selectedRouterId: selected,
        isRefreshing: selected != null,
      );
      _notify();
      if (selected != null) {
        await _fetch(
          routers.firstWhere((router) => router.id == selected),
          generation,
        );
      }
    } catch (error) {
      if (generation != _generation) return;
      _state = SubscribersState(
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
    _state = SubscribersState(
      routers: _state.routers,
      selectedRouterId: _state.selectedRouterId,
      subscribers: _state.subscribers,
      isRefreshing: true,
      lastUpdated: _state.lastUpdated,
    );
    _notify();
    await _fetch(router, generation);
  }

  Future<void> selectRouter(int? id) async {
    if (id == null ||
        id == _state.selectedRouterId ||
        !_state.routers.any((router) => router.id == id)) {
      return;
    }
    final router = _state.routers.firstWhere((item) => item.id == id);
    final generation = ++_generation;
    _state = SubscribersState(
      routers: _state.routers,
      selectedRouterId: id,
      isRefreshing: true,
    );
    _notify();
    await _fetch(router, generation);
  }

  Future<void> _fetch(RouterProfile router, int generation) async {
    try {
      final subscribers = await _subscribers.fetch(router);
      if (generation != _generation) return;
      _state = SubscribersState(
        routers: _state.routers,
        selectedRouterId: router.id,
        subscribers: subscribers,
        lastUpdated: DateTime.now(),
      );
    } catch (error) {
      if (generation != _generation) return;
      _state = SubscribersState(
        routers: _state.routers,
        selectedRouterId: router.id,
        subscribers: _state.subscribers,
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
