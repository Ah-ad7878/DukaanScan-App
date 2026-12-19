class DukaanConfig {
  static const bool isDirectApk = bool.fromEnvironment(
    'DIRECT_APK',
    defaultValue: false,
  );
}
