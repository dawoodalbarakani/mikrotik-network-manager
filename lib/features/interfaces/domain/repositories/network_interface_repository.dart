import '../../../routers/domain/entities/router_profile.dart';
import '../entities/network_interface.dart';

abstract interface class NetworkInterfaceRepository {
  Future<List<NetworkInterface>> fetch(RouterProfile router);
}
