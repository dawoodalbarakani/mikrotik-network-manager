import 'package:flutter/foundation.dart';

@immutable
class RouterProfile {
  const RouterProfile({
    required this.name,
    required this.address,
    required this.apiPort,
    required this.username,
    this.isConnectionVerified = false,
  });

  final String name;
  final String address;
  final int apiPort;
  final String username;
  final bool isConnectionVerified;
}

@immutable
class RouterManagementState {
  const RouterManagementState({this.routers = const []});
  final List<RouterProfile> routers;
}

class RouterManagementViewModel extends ChangeNotifier {
  RouterManagementState _state = const RouterManagementState();
  RouterManagementState get state => _state;

  void addRouter({
    required String name,
    required String address,
    required String apiPort,
    required String username,
  }) {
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
    final duplicate = _state.routers.any(
      (router) =>
          router.address.toLowerCase() == normalizedAddress.toLowerCase() &&
          router.apiPort == port,
    );
    if (duplicate) {
      throw const FormatException(
        'A router with this address and API port already exists.',
      );
    }

    _state = RouterManagementState(
      routers: List.unmodifiable([
        ..._state.routers,
        RouterProfile(
          name: normalizedName,
          address: normalizedAddress,
          apiPort: port,
          username: normalizedUsername,
        ),
      ]),
    );
    notifyListeners();
  }
}
