import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';

/// Batch operations service for SharedPreferences
/// Groups multiple operations into a single write to reduce I/O overhead
/// Particularly useful when performing multiple read/write operations in succession
@lazySingleton
class SharedPreferencesBatchService {
  final SharedPreferences _prefs;

  /// Queue of pending batch operations
  final Map<String, dynamic> _batchQueue = {};

  /// Indicates if a batch operation is in progress
  bool _batchInProgress = false;

  SharedPreferencesBatchService(this._prefs);

  /// Start a batch operation
  /// Multiple puts/removes can be queued and committed together
  void startBatch() {
    _batchInProgress = true;
    _batchQueue.clear();
  }

  /// Queue a string value to be saved
  void putString(String key, String value) {
    if (!_batchInProgress) {
      _prefs.setString(key, value);
    } else {
      _batchQueue[key] = ('string', value);
    }
  }

  /// Queue an integer value to be saved
  void putInt(String key, int value) {
    if (!_batchInProgress) {
      _prefs.setInt(key, value);
    } else {
      _batchQueue[key] = ('int', value);
    }
  }

  /// Queue a double value to be saved
  void putDouble(String key, double value) {
    if (!_batchInProgress) {
      _prefs.setDouble(key, value);
    } else {
      _batchQueue[key] = ('double', value);
    }
  }

  /// Queue a boolean value to be saved
  void putBool(String key, bool value) {
    if (!_batchInProgress) {
      _prefs.setBool(key, value);
    } else {
      _batchQueue[key] = ('bool', value);
    }
  }

  /// Queue a string list to be saved
  void putStringList(String key, List<String> value) {
    if (!_batchInProgress) {
      _prefs.setStringList(key, value);
    } else {
      _batchQueue[key] = ('stringList', value);
    }
  }

  /// Queue a key removal
  void remove(String key) {
    if (!_batchInProgress) {
      _prefs.remove(key);
    } else {
      _batchQueue[key] = ('remove', null);
    }
  }

  /// Commit all batched operations at once
  Future<void> commitBatch() async {
    if (!_batchInProgress || _batchQueue.isEmpty) {
      _batchInProgress = false;
      return;
    }

    try {
      // Apply all operations from the batch queue
      for (final entry in _batchQueue.entries) {
        final key = entry.key;
        final (type, value) = entry.value as (String, dynamic);

        switch (type) {
          case 'string':
            await _prefs.setString(key, value as String);
          case 'int':
            await _prefs.setInt(key, value as int);
          case 'double':
            await _prefs.setDouble(key, value as double);
          case 'bool':
            await _prefs.setBool(key, value as bool);
          case 'stringList':
            await _prefs.setStringList(key, value as List<String>);
          case 'remove':
            await _prefs.remove(key);
        }
      }

      _batchQueue.clear();
    } finally {
      _batchInProgress = false;
    }
  }

  /// Cancel pending batch operations
  void cancelBatch() {
    _batchQueue.clear();
    _batchInProgress = false;
  }

  /// Check if batch is in progress
  bool get isBatchInProgress => _batchInProgress;

  /// Get pending operations count
  int get pendingOperations => _batchQueue.length;

  /// Regular (non-batched) read operations
  String? getString(String key) => _prefs.getString(key);
  int? getInt(String key) => _prefs.getInt(key);
  double? getDouble(String key) => _prefs.getDouble(key);
  bool? getBool(String key) => _prefs.getBool(key);
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  /// Get all keys
  Set<String> getKeys() => _prefs.getKeys();

  /// Check if key exists
  bool containsKey(String key) => _prefs.containsKey(key);

  /// Clear all preferences
  Future<bool> clear() => _prefs.clear();

  /// Reload preferences from disk (useful after external changes)
  Future<void> reload() => _prefs.reload();
}
