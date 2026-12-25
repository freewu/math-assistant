import 'settings_store.dart';

/// 内存里的设置存储，供测试注入或临时会话使用。
class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore([Map<String, String>? initial])
    : values = <String, String>{...?initial};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async =>
      Map<String, String>.from(values);

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
