import 'package:flutter/material.dart';

enum Tenants { teknow, bygging, axiomos }

class TenantConfig {
  final String baseUrl;
  final String appName;
  final Color appBarColor;

  const TenantConfig({
    required this.baseUrl,
    required this.appName,
    required this.appBarColor,
  });
}

abstract class AppEnvironment {
  static late Tenants _tenant;
  static late TenantConfig _config;

  static Tenants get tenant => _tenant;
  static TenantConfig get config => _config;

  /// Centralized config map (no switch explosion later)
  static const Map<Tenants, TenantConfig> _tenantConfigs = {
    Tenants.teknow: TenantConfig(
      baseUrl: 'https://rohanbackend.axiomos.in',
      appName: 'Teknow Safety',
      appBarColor: Colors.white,
    ),
    Tenants.bygging: TenantConfig(
      baseUrl: 'https://rohan-testing.vercel.app',
      appName: 'Bygging Safety',
      appBarColor: Colors.red,
    ),
    Tenants.axiomos: TenantConfig(
      baseUrl: 'https://rohanbackend.axiomos.in',
      appName: 'Axiomos Safety',
      appBarColor: Colors.black,
    ),
  };

  static void setupEnv(Tenants tenant) {
    _tenant = tenant;
    _config = _tenantConfigs[tenant]!;
  }
}
