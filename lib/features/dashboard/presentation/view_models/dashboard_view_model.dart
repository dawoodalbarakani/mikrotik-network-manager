import 'package:flutter/foundation.dart';

enum RouterConnectionStatus { notConfigured }

@immutable
class DashboardState {
  const DashboardState({
    this.routerStatus = RouterConnectionStatus.notConfigured,
  });
  final RouterConnectionStatus routerStatus;
}

class DashboardViewModel extends ChangeNotifier {
  final DashboardState _state = const DashboardState();
  DashboardState get state => _state;
}
