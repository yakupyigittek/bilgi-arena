import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Loads Firebase client configuration supplied with --dart-define-from-file.
/// Keep real values in the ignored local .firebase-config.json file.
class FirebaseConfig {
  static const _androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const _webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const _webAuthDomain = String.fromEnvironment(
    'FIREBASE_WEB_AUTH_DOMAIN',
  );
  static const _webMeasurementId = String.fromEnvironment(
    'FIREBASE_WEB_MEASUREMENT_ID',
  );
  static const _windowsApiKey = String.fromEnvironment(
    'FIREBASE_WINDOWS_API_KEY',
  );
  static const _windowsAppId = String.fromEnvironment(
    'FIREBASE_WINDOWS_APP_ID',
  );
  static const _windowsAuthDomain = String.fromEnvironment(
    'FIREBASE_WINDOWS_AUTH_DOMAIN',
  );
  static const _windowsMeasurementId = String.fromEnvironment(
    'FIREBASE_WINDOWS_MEASUREMENT_ID',
  );
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return FirebaseOptions(
        apiKey: _required('FIREBASE_WEB_API_KEY', _webApiKey),
        appId: _required('FIREBASE_WEB_APP_ID', _webAppId),
        messagingSenderId: _required(
          'FIREBASE_MESSAGING_SENDER_ID',
          _messagingSenderId,
        ),
        projectId: _required('FIREBASE_PROJECT_ID', _projectId),
        authDomain: _optional(_webAuthDomain),
        storageBucket: _optional(_storageBucket),
        measurementId: _optional(_webMeasurementId),
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return FirebaseOptions(
          apiKey: _required('FIREBASE_ANDROID_API_KEY', _androidApiKey),
          appId: _required('FIREBASE_ANDROID_APP_ID', _androidAppId),
          messagingSenderId: _required(
            'FIREBASE_MESSAGING_SENDER_ID',
            _messagingSenderId,
          ),
          projectId: _required('FIREBASE_PROJECT_ID', _projectId),
          storageBucket: _optional(_storageBucket),
        );
      case TargetPlatform.windows:
        return FirebaseOptions(
          apiKey: _required('FIREBASE_WINDOWS_API_KEY', _windowsApiKey),
          appId: _required('FIREBASE_WINDOWS_APP_ID', _windowsAppId),
          messagingSenderId: _required(
            'FIREBASE_MESSAGING_SENDER_ID',
            _messagingSenderId,
          ),
          projectId: _required('FIREBASE_PROJECT_ID', _projectId),
          authDomain: _optional(_windowsAuthDomain),
          storageBucket: _optional(_storageBucket),
          measurementId: _optional(_windowsMeasurementId),
        );
      default:
        throw UnsupportedError(
          'Firebase yapılandırması bu platform için tanımlı değil.',
        );
    }
  }

  static String _required(String name, String value) {
    if (value.isEmpty || value.startsWith('YOUR_')) {
      throw StateError(
        'Firebase ayarı eksik: $name. '
        'firebase_config.example.json dosyasını .firebase-config.json '
        'olarak kopyalayıp kendi Firebase değerlerinizi girin.',
      );
    }
    return value;
  }

  static String? _optional(String value) => value.isEmpty ? null : value;
}
