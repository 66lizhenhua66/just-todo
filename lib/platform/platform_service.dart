abstract class PlatformService {
  String get platformName;
  bool get supportsNearbySync => false;
  Future<void> init() async {}
  Future<List<DiscoveredDevice>> discoverNearbyDevices() async => [];
}

class DiscoveredDevice {
  final String id;
  final String name;
  final String address;

  const DiscoveredDevice(
      {required this.id, required this.name, required this.address});
}
