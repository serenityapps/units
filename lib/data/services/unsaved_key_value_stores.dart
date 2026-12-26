import 'package:serenity_core/serenity_core.dart';

/// Key-value stores that live in memory only: used when the preferences file
/// can't be opened, so the app still works for this session, unsaved.
KeyValueStores unsavedKeyValueStores() => KeyValueStores(
  backedUp: _MemoryStore(),
  deviceLocal: _MemoryStore(),
  session: _MemoryStore(),
);

class _MemoryStore implements KeyValueStore {
  final Map<String, Object> _values = {};

  @override
  Object? get(String key) => _values[key];

  Future<Result<void>> _set(String key, Object value) async {
    _values[key] = value;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> setBool(String key, bool value) => _set(key, value);

  @override
  Future<Result<void>> setInt(String key, int value) => _set(key, value);

  @override
  Future<Result<void>> setDouble(String key, double value) => _set(key, value);

  @override
  Future<Result<void>> setString(String key, String value) => _set(key, value);

  @override
  Future<Result<void>> remove(String key) async {
    _values.remove(key);
    return const Result.ok(null);
  }
}
