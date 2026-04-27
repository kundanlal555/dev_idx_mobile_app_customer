import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ImageCacheHelper {
  static final CacheManager _cacheManager = DefaultCacheManager(

  );


  static final customCacheManger = CacheManager(

    Config(
      "customCacheKey",
      maxNrOfCacheObjects: 500,
      stalePeriod: Duration(hours: 12),
      fileService: HttpFileService(),
      repo: JsonCacheInfoRepository(databaseName: "customCacheKey"),



    ),
  );

  static Future<void> clearAllCache() async {

    await _cacheManager.emptyCache();


    await customCacheManger.emptyCache();
  }
}
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter_cache_manager/flutter_cache_manager.dart';

// import '../AppUtils/app_export_file.dart';
//
// class ReelsCacheManager extends CacheManager {
//   static const key = 'reelsCache';
//   ReelsCacheManager()
//       : super(
//     Config(
//       key,
//       stalePeriod: const Duration(days: 14),   // longer lived
//       maxNrOfCacheObjects: 800,                // tune to feed size
//       repo: JsonCacheInfoRepository(databaseName: key),
//       fileService: HttpFileService(),
//       // IOFileSystem(key) is fine; leaving default is also fine
//     ),
//   );
//
// }
//
// final reelsCache = ReelsCacheManager();
//
// class ReelsCache {
//   ReelsCache._();
//   static final ReelsCache I = ReelsCache._();
//
//   // Tune these to your app/device class
//   static const String _key = 'reelsCache';
//   static const Duration _stale = Duration(days: 14);
//   static const int _maxObjects = 800;
//
//   late final CacheManager cache = CacheManager(
//     Config(
//       _key,
//       stalePeriod: _stale,
//       maxNrOfCacheObjects: _maxObjects,
//       repo: JsonCacheInfoRepository(databaseName: _key),
//       fileService: HttpFileService(),
//       // fileSystem: IOFileSystem(_key), // optional; default is fine
//     ),
//   );
//
//   /// Ensures the image file is on disk (no network during paint).
//   Future<void> warmDisk(String url) async {
//     await cache.getSingleFile(url);
//   }
//
//   /// Ensures the image is decoded in memory (no first-frame hitch).
//   /// Provide a target width/height to avoid huge decodes.
//   Future<void> warmDecode(
//       BuildContext context,
//       String url, {
//         int? targetWidth,
//         int? targetHeight,
//       }) async {
//     ImageProvider provider =
//     CachedNetworkImageProvider(url, cacheManager: cache);
//     if (targetWidth != null || targetHeight != null) {
//       provider = ResizeImage(provider, width: targetWidth, height: targetHeight);
//     }
//     await precacheImage(provider, context);
//   }
//
//   /// Convenience: warm DISK + DECODE.
//   Future<void> warm(
//       BuildContext context,
//       String url, {
//         int? targetWidth,
//         int? targetHeight,
//       }) async {
//     await warmDisk(url);
//     await warmDecode(context, url, targetWidth: targetWidth, targetHeight: targetHeight);
//   }
//
//   /// Warm a sequence of URLs. By default, warms sequentially to avoid jank.
//   Future<void> warmBatch(
//       BuildContext context,
//       Iterable<String> urls, {
//         int? targetWidth,
//         int? targetHeight,
//         bool concurrent = false, // set true only for non-critical images
//       }) async {
//     if (concurrent) {
//       await Future.wait(urls.map((u) =>
//           warm(context, u, targetWidth: targetWidth, targetHeight: targetHeight)));
//     } else {
//       for (final u in urls) {
//         await warm(context, u, targetWidth: targetWidth, targetHeight: targetHeight);
//       }
//     }
//   }
//
//   /// Clear only metadata for stale items (keeps valid cached files).
//   Future<void> removeStale() async => cache.store.emptyCache();
//
//   /// Nukes everything for this cache.
//   Future<void> clearAll() async => cache.emptyCache();
// }
//
// /// Helper widget image provider using the reels cache.
// /// Use this in your UI for instantaneous hits after warmup.
// ImageProvider reelsImageProvider(String url) =>
//     CachedNetworkImageProvider(url, cacheManager: ReelsCache.I.cache);