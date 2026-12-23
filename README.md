# video_feed_pool

Keep a bounded window of video controllers with serialized creation, disposal and feed updates.

## Install from GitHub

Add this entry to your app’s dependencies in pubspec.yaml and run `flutter pub get`. Pin a reviewed commit instead of main for reproducible builds.

~~~yaml
dependencies:
  video_feed_pool:
    git:
      url: https://github.com/kalai7788/video_feed_pool.git
      ref: main
~~~

## Using it with [video_player](https://pub.dev/packages/video_player)

This is an independent helper. Add the plugin separately and import `package:video_feed_pool/video_feed_pool.dart`. The snippet uses app-specific callbacks and assumes the plugin is imported.

~~~dart
final pool = VideoFeedPool<Uri, VideoPlayerController>(
  capacity: 2,
  create: initializeController,
  release: (controller) => controller.dispose(),
);
if (await pool.show([current, next])) {
  await pool[current]?.play();
}
~~~

Initialize each controller before returning it and dispose it if initialization fails. Pause the previous video before changing pages. A superseded update returns false. Await pool.close() on teardown. Profile decoder usage on target devices.

## Tests

Run `dart pub get` and `dart test` in this repository. See the [test cases](test/video_feed_pool_test.dart) for executable examples.

[MIT license](LICENSE)
