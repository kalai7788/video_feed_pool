import 'package:test/test.dart';
import 'package:video_feed_pool/video_feed_pool.dart';

void main() {
  test('bounds active controllers and disposes on close', () async {
    final active = <int>{};
    final pool = VideoFeedPool<int, int>(capacity: 2,
      create: (key) async {
        active.add(key);
        expect(active.length, lessThanOrEqualTo(2));
        return key;
      }, release: (key) async { active.remove(key); });
    await pool.show([1, 2, 3]);
    expect(active, {1, 2});
    final stale = pool.show([3]);
    final latest = pool.show([4, 4, 5]);
    expect(await stale, isFalse);
    expect(await latest, isTrue);
    expect(active, {4, 5});
    await pool.close();
    expect(active, isEmpty);
    expect(() => pool.show([6]), throwsStateError);
  });
}
