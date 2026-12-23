import 'dart:convert';

/// Isolated in-memory database backing `MockApi`.
///
/// Every document written or read is deep-cloned so callers cannot mutate
/// server state without issuing an explicit API call.
class InMemoryStore {
  final Map<String, Map<String, Map<String, dynamic>>> _collections =
      <String, Map<String, Map<String, dynamic>>>{};
  final Map<String, dynamic> _keyValues = <String, dynamic>{};
  final Map<String, dynamic> _idempotencyCache = <String, dynamic>{};
  final Set<String> _validTokens = <String>{'mock-demo-token'};
  int _idSequence = 1000;

  /// Generates a unique sequential ID for [collection].
  String nextId([String collection = 'doc']) {
    _idSequence++;
    final prefix = collection.isEmpty ? 'doc' : collection;
    return '${prefix}_$_idSequence';
  }

  /// Registers a valid bearer token in memory.
  void registerToken(String token) {
    if (token.trim().isNotEmpty) {
      _validTokens.add(token.trim());
    }
  }

  /// Revokes a bearer token from memory.
  void revokeToken(String token) {
    _validTokens.remove(token.trim());
  }

  /// Checks whether [token] is currently active.
  bool isTokenValid(String? token) {
    if (token == null || token.trim().isEmpty) {
      return false;
    }
    return _validTokens.contains(token.trim());
  }

  /// Seeds [collection] with [documents]. Each document must have an `id`
  /// (or one will be generated automatically).
  void seedCollection(
    String collection,
    List<Map<String, dynamic>> documents, {
    bool clearExisting = false,
  }) {
    final table = _collections.putIfAbsent(
      collection,
      () => <String, Map<String, dynamic>>{},
    );
    if (clearExisting) {
      table.clear();
    }
    final nowIso = DateTime.now().toUtc().toIso8601String();
    for (final rawDoc in documents) {
      final copy = _deepCloneMap(rawDoc);
      final id = (copy['id']?.toString().trim().isNotEmpty ?? false)
          ? copy['id'].toString().trim()
          : nextId(collection);
      copy
        ..['id'] = id
        ..putIfAbsent('createdAt', () => nowIso)
        ..putIfAbsent('updatedAt', () => nowIso);
      table[id] = copy;
    }
  }

  /// Returns all documents in [collection] as deep copies.
  List<Map<String, dynamic>> list(String collection) {
    final table = _collections[collection];
    if (table == null) {
      return <Map<String, dynamic>>[];
    }
    return table.values.map(_deepCloneMap).toList();
  }

  /// Reads a single document by [id] from [collection], or `null` if missing.
  Map<String, dynamic>? findById(String collection, String id) {
    final doc = _collections[collection]?[id];
    return doc == null ? null : _deepCloneMap(doc);
  }

  /// Inserts a new document into [collection]. Returns the stored copy.
  Map<String, dynamic> insert(
    String collection,
    Map<String, dynamic> payload, {
    String? id,
  }) {
    final table = _collections.putIfAbsent(
      collection,
      () => <String, Map<String, dynamic>>{},
    );
    final copy = _deepCloneMap(payload);
    final resolvedId =
        id ??
        ((copy['id']?.toString().trim().isNotEmpty ?? false)
            ? copy['id'].toString().trim()
            : nextId(collection));
    final nowIso = DateTime.now().toUtc().toIso8601String();

    copy['id'] = resolvedId;
    copy['createdAt'] = copy['createdAt'] ?? nowIso;
    copy['updatedAt'] = nowIso;
    table[resolvedId] = copy;
    return _deepCloneMap(copy);
  }

  /// Replaces or patches an existing document in [collection].
  /// Returns `null` if [id] does not exist.
  Map<String, dynamic>? update(
    String collection,
    String id,
    Map<String, dynamic> payload, {
    bool merge = true,
  }) {
    final table = _collections[collection];
    final existing = table?[id];
    if (table == null || existing == null) {
      return null;
    }

    final incoming = _deepCloneMap(payload);
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final updated = merge
        ? <String, dynamic>{..._deepCloneMap(existing), ...incoming}
        : <String, dynamic>{
            ...incoming,
            'createdAt': existing['createdAt'] ?? nowIso,
          };

    updated['id'] = id;
    updated['updatedAt'] = nowIso;
    table[id] = updated;
    return _deepCloneMap(updated);
  }

  /// Deletes [id] from [collection]. Returns `true` if a record was removed.
  bool delete(String collection, String id) {
    return _collections[collection]?.remove(id) != null;
  }

  /// Returns count of documents in [collection].
  int count(String collection) => _collections[collection]?.length ?? 0;

  /// Lists all active collection names.
  List<String> get collectionNames =>
      _collections.keys.toList(growable: false);

  /// Stores an arbitrary value in memory by [key].
  void setValue(String key, dynamic value) {
    _keyValues[key] = _deepCloneDynamic(value);
  }

  /// Reads an arbitrary value from memory by [key].
  T? getValue<T>(String key) {
    final val = _keyValues[key];
    if (val == null) {
      return null;
    }
    return _deepCloneDynamic(val) as T;
  }

  /// Reads a cached response for an `Idempotency-Key`, if present.
  dynamic readIdempotentResponse(String key) {
    if (!_idempotencyCache.containsKey(key)) {
      return null;
    }
    return _deepCloneDynamic(_idempotencyCache[key]);
  }

  /// Checks if an `Idempotency-Key` was already processed.
  bool hasIdempotencyKey(String key) => _idempotencyCache.containsKey(key);

  /// Caches a response payload for an `Idempotency-Key`.
  void writeIdempotentResponse(String key, dynamic value) {
    _idempotencyCache[key] = _deepCloneDynamic(value);
  }

  /// Clears all collections, key-values, and idempotency caches.
  void reset() {
    _collections.clear();
    _keyValues.clear();
    _idempotencyCache.clear();
    _validTokens
      ..clear()
      ..add('mock-demo-token');
    _idSequence = 1000;
  }

  Map<String, dynamic> _deepCloneMap(Map<String, dynamic> source) {
    return jsonDecode(jsonEncode(source)) as Map<String, dynamic>;
  }

  dynamic _deepCloneDynamic(dynamic source) {
    return jsonDecode(jsonEncode(source));
  }
}
