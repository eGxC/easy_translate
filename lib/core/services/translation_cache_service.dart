import 'package:injectable/injectable.dart';

/// Translation result cache entry
class _CacheEntry {
  final String translatedText;
  final DateTime timestamp;

  _CacheEntry({
    required this.translatedText,
    required this.timestamp,
  });

  /// Check if cache entry is still valid (1 hour default)
  bool isValid({Duration validity = const Duration(hours: 1)}) {
    return DateTime.now().difference(timestamp) < validity;
  }
}

/// Service for caching translation results
/// Reduces API calls for common phrases and improves response time
@lazySingleton
class TranslationCacheService {
  // Cache format: "${sourceText}_${sourceLang}_${targetLang}" -> translation
  final Map<String, _CacheEntry> _cache = {};

  // Statistics
  int _hits = 0;
  int _misses = 0;

  static const int maxCacheSize = 500; // Keep last 500 translations
  static const Duration cacheValidity = Duration(hours: 1);

  /// Get cached translation if exists and is valid
  String? get(
    String sourceText, {
    required String sourceLang,
    required String targetLang,
  }) {
    final key = _buildKey(sourceText, sourceLang, targetLang);
    final entry = _cache[key];

    if (entry != null && entry.isValid(validity: cacheValidity)) {
      _hits++;
      return entry.translatedText;
    } else if (entry != null) {
      // Expired entry - remove it
      _cache.remove(key);
    }

    _misses++;
    return null;
  }

  /// Put translation result in cache
  void put(
    String sourceText,
    String translatedText, {
    required String sourceLang,
    required String targetLang,
  }) {
    final key = _buildKey(sourceText, sourceLang, targetLang);

    // Check cache size - remove oldest entry if at capacity
    if (_cache.length >= maxCacheSize) {
      // Remove the oldest entry
      final oldestKey = _cache.entries
          .reduce((a, b) => a.value.timestamp.isBefore(b.value.timestamp) ? a : b)
          .key;
      _cache.remove(oldestKey);
    }

    _cache[key] = _CacheEntry(
      translatedText: translatedText,
      timestamp: DateTime.now(),
    );
  }

  /// Clear entire cache
  void clear() {
    _cache.clear();
    _hits = 0;
    _misses = 0;
  }

  /// Clear expired entries
  void clearExpired() {
    final keysToRemove = _cache.entries
        .where((e) => !e.value.isValid(validity: cacheValidity))
        .map((e) => e.key)
        .toList();

    for (final key in keysToRemove) {
      _cache.remove(key);
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getStats() {
    return {
      'size': _cache.length,
      'maxSize': maxCacheSize,
      'hits': _hits,
      'misses': _misses,
      'hitRate': _hits + _misses > 0
          ? (_hits / (_hits + _misses) * 100).toStringAsFixed(1) + '%'
          : 'N/A',
      'utilization': '${(_cache.length / maxCacheSize * 100).toStringAsFixed(1)}%',
    };
  }

  String _buildKey(String sourceText, String sourceLang, String targetLang) {
    return '${sourceText.trim()}_${sourceLang}_$targetLang';
  }
}
