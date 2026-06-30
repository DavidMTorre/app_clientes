import '../constants/app_constants.dart';
import 'environment.dart';

class AppConfig {
  AppConfig._({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.appName,
    required this.environmentName,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String appName;
  final String environmentName;

  static AppConfig? _instance;

  static AppConfig get instance {
    final config = _instance;
    if (config == null) {
      throw StateError('AppConfig has not been initialized.');
    }
    return config;
  }

  static void initialize(Environment environment) {
    _instance = switch (environment) {
      Environment.development => AppConfig._(
          supabaseUrl: 'https://placeholder-dev.supabase.co',
          supabaseAnonKey: 'dev-anon-key-placeholder',
          appName: AppConstants.appName,
          environmentName: 'development',
        ),
      Environment.production => AppConfig._(
          supabaseUrl: 'https://placeholder-prod.supabase.co',
          supabaseAnonKey: 'prod-anon-key-placeholder',
          appName: AppConstants.appName,
          environmentName: 'production',
        ),
    };
  }
}
