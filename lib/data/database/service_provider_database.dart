// Store instances of service providers

import 'package:airtel_airtime_scanner/data/models/service_provider.dart';

class ServiceProvidersDatabase {
  // Static instance of Safaricom service provider
  static ServiceProvider safaricom = ServiceProvider(
    prefix: "*141*",
    name: "Safaricom",
  );
}
