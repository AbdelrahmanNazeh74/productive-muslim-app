import 'dart:convert';
import 'dart:io';

/// Path of the Isar binary that ships inside `isar_community_flutter_libs`, so tests can
/// open a real database without downloading anything.
String isarTestLibraryPath() {
  final config =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
          as Map<String, dynamic>;
  final package = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'isar_community_flutter_libs');
  final root = Uri.parse('${package['rootUri']}/');
  final file = switch (Platform.operatingSystem) {
    'macos' => 'macos/libisar.dylib',
    'windows' => 'windows/isar.dll',
    _ => 'linux/libisar.so',
  };
  return root.resolve(file).toFilePath();
}
