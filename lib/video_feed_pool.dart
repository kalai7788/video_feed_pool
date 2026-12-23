import 'dart:async';

/// Serializes changes to a bounded set of video controllers. The caller
/// chooses the visible item and its neighbours, in priority order.
class VideoFeedPool<K extends Object, V extends Object> {
  VideoFeedPool({required this.create, required this.release, this.capacity = 3}) {
    if (capacity < 1) throw ArgumentError.value(capacity);
  }
  final int capacity;
  final Future<V> Function(K) create;
  final Future<void> Function(V) release;
  final _live = <K, V>{};
  Future<void> _tail = Future.value();
  bool _closed = false;
  int _version = 0;

  V? operator [](K key) => _live[key];
  int get length => _live.length;

  /// Discard obsolete queued updates. Returns false if superseded.
  Future<bool> show(Iterable<K> priority) {
    if (_closed) throw StateError('Pool closed');
    final wanted = <K>{};
    for (final key in priority) {
      wanted.add(key);
      if (wanted.length == capacity) break;
    }
    return _schedule(wanted);
  }

  Future<bool> _schedule(Set<K> wanted) {
    final ticket = ++_version;
    final result = _tail.then((_) async {
      for (final key in _live.keys.toList()) {
        if (ticket != _version) return false;
        if (wanted.contains(key)) continue;
        await release(_live[key]!);
        _live.remove(key);
      }
      for (final key in wanted) {
        if (ticket != _version) return false;
        if (!_live.containsKey(key)) _live[key] = await create(key);
      }
      return ticket == _version;
    });
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// A failed disposal remains tracked. Call close again to retry.
  Future<void> close() async {
    _closed = true;
    await _schedule(<K>{});
  }
}
