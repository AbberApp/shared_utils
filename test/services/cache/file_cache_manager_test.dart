import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_utils/src/services/cache/file_cache_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDocs;
  final Map<String, File> store = <String, File>{};

  setUpAll(() async {
    tempDocs = await Directory.systemTemp.createTemp('file_cache_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async {
            if (call.method == 'getApplicationDocumentsDirectory') {
              return tempDocs.path;
            }
            return null;
          },
        );
  });

  tearDownAll(() async {
    if (tempDocs.existsSync()) {
      await tempDocs.delete(recursive: true);
    }
  });

  setUp(() {
    store.clear();
  });

  test('hashes keys longer than 255 chars and keeps short keys unchanged', () async {
    final List<int> payload = List<int>.filled(200, 7);
    FileCacheManager.init(
      download: (String url, {dynamic queryParameters, bool isLoading = true}) async =>
          Response<dynamic>(
            requestOptions: RequestOptions(path: url),
            statusCode: 200,
            data: payload,
            headers: Headers.fromMap(<String, List<String>>{
              'content-type': <String>['audio/mp4'],
            }),
          ),
      containsKey: store.containsKey,
      getFile: (String key) => store[key]!,
      saveFile: (String key, File file) => store[key] = file,
      deleteKey: store.remove,
    );

    const String shortUrl = 'https://abber.co/media/short.m4a';
    final File shortFile = await FileCacheManager.instance.saveAndGetFile(shortUrl);
    expect(shortFile.existsSync(), isTrue);
    expect(store.containsKey(shortUrl), isTrue);

    final String longUrl =
        'https://abber.co/private-chat-media/media/chat/FileUpload/2026/11/03/52/'
        '3586279adcd35026_d11e65e8065841ac9df596723ad0253a.m4a?'
        'X-Amz-Algorithm=AWS4-HMAC-SHA256&'
        'X-Amz-Credential=AKIAX45TRTI2KTRFH7E5%2F20261217%2Feu-central-1%2Fs3%2Faws4_request&'
        'X-Amz-Date=20261217T092333Z&X-Amz-Expires=21600&X-Amz-SignedHeaders=host&'
        'X-Amz-Signature=${'a' * 64}';
    expect(longUrl.length, greaterThan(255));

    final File longFile = await FileCacheManager.instance.saveAndGetFile(longUrl);
    expect(longFile.existsSync(), isTrue);
    expect(store.containsKey(longUrl), isFalse);
    final String hashedKey = store.keys.firstWhere((String k) => k.startsWith('file_cache:'));
    expect(hashedKey.length, lessThanOrEqualTo(255));

    // Second call hits cache and deleteFileCache removes it via the same hashed key.
    final File cachedLongFile = await FileCacheManager.instance.saveAndGetFile(longUrl);
    expect(cachedLongFile.path, longFile.path);

    FileCacheManager.instance.deleteFileCache(longUrl);
    expect(store.containsKey(hashedKey), isFalse);
    expect(longFile.existsSync(), isFalse);
  });
}
