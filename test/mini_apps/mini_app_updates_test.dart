import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:island/mini_apps/host/mini_app_updates.dart';
import 'package:island/mini_apps/models/mini_app_manifest.dart';

void main() {
  test('rejects insecure update origins', () {
    expect(
      () => MiniAppUpdates(
        Uri.parse('http://example.org/'),
        'a' * 512,
        Directory.systemTemp,
        '1.0.0',
      ),
      throwsFormatException,
    );
  });

  // Exercise the actual publisher against the Dart verifier without storing
  // test signing keys in the repository.
  test(
    'signed releases are atomic, scoped, compatible and recoverable',
    () async {
      final tmp = await Directory.systemTemp.createTemp('webf-release-');
      addTearDown(() => tmp.delete(recursive: true));
      final assets = await Directory(
        '${tmp.path}/assets/demo/assets',
      ).create(recursive: true);
      final output = Directory('${tmp.path}/public');
      final cache = Directory('${tmp.path}/cache');
      final description = {
        'id': 'demo',
        'entry': 'index.html',
        'version': '1.0.0',
        'apiVersion': 1,
        'icon': 'D',
        'name': {'en': 'Demo'},
        'description': {'en': 'Demo'},
      };
      final app = MiniAppManifest.fromJson(description);

      Future<String> publish(
        String version, {
        int api = 1,
        String min = '1.0.0',
      }) async {
        await File('${tmp.path}/assets/manifest.json').writeAsString(
          jsonEncode({
            'apps': [
              {...description, 'version': version, 'apiVersion': api},
            ],
          }),
        );
        await File(
          '${assets.parent.path}/index.html',
        ).writeAsString('<html>$version</html>');
        await File(
          '${assets.path}/main.js',
        ).writeAsString('version="$version"');
        final result = await Process.run('python3', [
          '-B',
          '-c',
          '''
import sys, subprocess
from pathlib import Path
from package_update import package
root = Path(sys.argv[1])
key = root / "test.pem"
if not key.exists():
    subprocess.run(["openssl", "genrsa", "-out", key, "2048"], check=True)
print(package(root / "assets", "demo", sys.argv[2], key, root / "public"))
''',
          tmp.path,
          min,
        ], workingDirectory: 'webf');
        expect(result.exitCode, 0, reason: result.stderr.toString());
        return result.stdout.toString().trim();
      }

      final key = await publish('1.2.0');
      var downloads = 0;
      var corrupt = false;
      Future<Uint8List> fetch(Uri uri, int limit) async {
        final name = uri.pathSegments.last;
        final bytes = await File('${output.path}/$name').readAsBytes();
        if (name.endsWith('.zip')) {
          downloads++;
          if (corrupt) bytes[0] ^= 1;
        }
        return bytes;
      }

      final updates = MiniAppUpdates(
        Uri.parse('https://example.org/webf/'),
        key,
        cache,
        '1.0.0',
        fetch: fetch,
      );
      expect(await updates.current(app), isNull);
      await Future.wait([updates.refresh(app), updates.refresh(app)]);
      await updates.refresh(app);
      expect(downloads, 1);
      final cached = (await updates.current(app))!;
      expect(utf8.decode(cached.files['assets/main.js']!), 'version="1.2.0"');
      expect(cached.version, '1.2.0');
      expect(
        await updates.current(
          MiniAppManifest.fromJson({...description, 'version': '1.3.0'}),
        ),
        isNull,
      );

      await publish('1.10.0', min: '2.0.0');
      await expectLater(updates.refresh(app), throwsFormatException);
      await publish('1.10.0', api: 2);
      await expectLater(updates.refresh(app), throwsFormatException);
      final descriptor = File('${output.path}/demo.json');
      final envelope = jsonDecode(await descriptor.readAsString()) as Map;
      envelope['signature'] = base64Encode(Uint8List(256));
      await descriptor.writeAsString(jsonEncode(envelope));
      await expectLater(updates.refresh(app), throwsFormatException);
      expect(downloads, 1);

      await publish('1.10.0');
      corrupt = true;
      await expectLater(updates.refresh(app), throwsFormatException);
      expect((await updates.current(app))!.version, '1.2.0');
      corrupt = false;
      await updates.refresh(app);
      final latest = (await updates.current(app))!;
      expect(latest.version, '1.10.0');
      await latest.reject();
      await updates.refresh(app);
      expect(downloads, 3);
      expect((await updates.current(app))!.version, '1.2.0');
      await File('${cache.path}/demo/1.2.0/app.zip').writeAsString('broken');
      expect(await updates.current(app), isNull);
    },
    skip: !Platform.isLinux,
  );
}
