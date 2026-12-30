import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:island/mini_apps/models/mini_app_manifest.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart' as pc;

const _maxZip = 32 << 20;
const _maxDescriptor = 16384;
final _version = RegExp(r'^(0|[1-9][0-9]{0,7})(\.(0|[1-9][0-9]{0,7})){2}$');

int _compare(String a, String b) {
  if (!_version.hasMatch(a) || !_version.hasMatch(b)) {
    throw const FormatException('Invalid mini app version');
  }
  final left = a.split('.');
  final right = b.split('.');
  for (var i = 0; i < 3; i++) {
    final difference = int.parse(left[i]) - int.parse(right[i]);
    if (difference != 0) return difference;
  }
  return 0;
}

Future<Uint8List> _download(Uri uri, int limit) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    Future<Uint8List> read() async {
      final request = await client.getUrl(uri);
      request.followRedirects = false;
      final response = await request.close();
      if (response.statusCode != 200 || response.contentLength > limit) {
        throw const HttpException('Unexpected update response');
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response) {
        if (bytes.length + chunk.length > limit) {
          throw const FormatException('Oversized update');
        }
        bytes.add(chunk);
      }
      return bytes.takeBytes();
    }

    return await read().timeout(const Duration(seconds: 60));
  } finally {
    client.close(force: true);
  }
}

// Only signed, size-bounded archives reach the decoder. Never extract executable
// content to arbitrary filesystem paths or mix files from different releases.
Map<String, Uint8List> _decode(Uint8List bytes, String digest, String entry) {
  if (bytes.length > _maxZip || sha256.convert(bytes).toString() != digest) {
    throw const FormatException('Invalid mini app checksum');
  }
  final archive = ZipDecoder().decodeBytes(bytes);
  var remaining = 96 << 20;
  final files = <String, Uint8List>{};
  if (archive.length > 4096) throw const FormatException('Too many assets');
  for (final file in archive) {
    final name = file.name;
    if (!file.isFile ||
        file.isSymbolicLink ||
        name.startsWith('/') ||
        name.contains('..') ||
        name.contains('\\') ||
        file.size < 0 ||
        file.size > remaining) {
      throw const FormatException('Invalid mini app asset');
    }
    final data = file.content;
    if (data.length != file.size) {
      throw const FormatException('Invalid asset size');
    }
    remaining -= data.length;
    files[name] = data;
  }
  if (files[entry]?.isNotEmpty != true) {
    throw const FormatException('Missing entry');
  }
  return files;
}

class MiniAppRelease {
  MiniAppRelease(this.version, this.files, this._directory);

  final String version;
  final Map<String, Uint8List> files;
  final Directory _directory;

  Future<void> reject() async {
    await File('${_directory.path}/rejected').create();
  }
}

class MiniAppUpdates {
  MiniAppUpdates(
    this.base,
    this.modulus,
    this.root,
    this.hostVersion, {
    this.fetch = _download,
  }) {
    if (base.scheme != 'https' ||
        base.host.isEmpty ||
        !base.path.endsWith('/') ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        !{512, 768, 1024}.contains(modulus.length) ||
        !RegExp(r'^[a-fA-F0-9]+$').hasMatch(modulus)) {
      throw const FormatException('Invalid WebF update configuration');
    }
  }

  final Uri base;
  final String modulus;
  final Directory root;
  final String hostVersion;
  final Future<Uint8List> Function(Uri, int) fetch;
  final _pending = <String, Future<void>>{};

  static Future<MiniAppUpdates?>? _configured;

  static Future<MiniAppUpdates?> configured() => _configured ??= _configure();

  static Future<MiniAppUpdates?> _configure() async {
    const url = String.fromEnvironment('WEBF_UPDATE_URL');
    const key = String.fromEnvironment('WEBF_UPDATE_RSA_N');
    if (url.isEmpty ||
        key.isEmpty ||
        !(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      return null;
    }
    final support = await getApplicationSupportDirectory();
    return MiniAppUpdates(
      Uri.parse(url),
      key,
      Directory('${support.path}/webf-updates'),
      (await PackageInfo.fromPlatform()).version,
    );
  }

  ({String version, String digest}) _verify(
    MiniAppManifest app,
    Uint8List bytes,
  ) {
    if (bytes.length > _maxDescriptor) throw const FormatException();
    final envelope = jsonDecode(utf8.decode(bytes)) as Map;
    final payload = base64Decode(envelope['payload'] as String);
    final signature = base64Decode(envelope['signature'] as String);
    final key = pc.RSAPublicKey(
      BigInt.parse(modulus, radix: 16),
      BigInt.from(65537),
    );
    final verifier = pc.Signer('SHA-256/RSA')
      ..init(false, pc.PublicKeyParameter<pc.RSAPublicKey>(key));
    if (signature.length * 2 != modulus.length ||
        !verifier.verifySignature(payload, pc.RSASignature(signature))) {
      throw const FormatException('Invalid WebF release signature');
    }
    final data = jsonDecode(utf8.decode(payload)) as Map;
    final version = data['version'] as String;
    final digest = data['sha256'] as String;
    if (data['id'] != app.id ||
        data['entry'] != app.entry ||
        data['apiVersion'] != miniAppApiVersion ||
        _compare(data['minHost'] as String, hostVersion) > 0 ||
        _compare(version, app.version) <= 0 ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(digest)) {
      throw const FormatException('Incompatible WebF release');
    }
    return (version: version, digest: digest);
  }

  Directory _folder(MiniAppManifest app) => Directory('${root.path}/${app.id}');

  Future<List<String>> _versions(MiniAppManifest app) async {
    final folder = _folder(app);
    if (!await folder.exists()) return [];
    final entries = await folder
        .list(followLinks: false)
        .where((e) => e is Directory)
        .map((e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last)
        .where(_version.hasMatch)
        .toList();
    return entries..sort((a, b) => _compare(b, a));
  }

  Future<MiniAppRelease?> current(MiniAppManifest app) async {
    for (final version in await _versions(app)) {
      final dir = Directory('${_folder(app).path}/$version');
      try {
        if (await File('${dir.path}/rejected').exists()) continue;
        final descriptor = File('${dir.path}/release.json');
        final archive = File('${dir.path}/app.zip');
        if (await descriptor.length() > _maxDescriptor ||
            await archive.length() > _maxZip) {
          continue;
        }
        final release = _verify(app, await descriptor.readAsBytes());
        if (release.version != version) continue;
        final bytes = await archive.readAsBytes();
        final entry = app.entry ?? '${app.id}.html';
        final files = await Isolate.run(
          () => _decode(bytes, release.digest, entry),
        );
        return MiniAppRelease(version, files, dir);
      } catch (error) {
        debugPrint('Skipping invalid ${app.id} $version: ${error.runtimeType}');
      }
    }
    return null;
  }

  Future<void> refresh(MiniAppManifest app) => _pending.putIfAbsent(
    app.id,
    () => _refresh(app).whenComplete(() {
      _pending.remove(app.id);
    }),
  );

  Future<void> _refresh(MiniAppManifest app) async {
    final descriptor = await fetch(
      base.resolve('${app.id}.json'),
      _maxDescriptor,
    );
    final release = _verify(app, descriptor);
    final versions = await _versions(app);
    if (versions.isNotEmpty && _compare(release.version, versions.first) <= 0) {
      return;
    }
    final data = await fetch(base.resolve('${release.digest}.zip'), _maxZip);
    final entry = app.entry ?? '${app.id}.html';
    await Isolate.run(() {
      _decode(data, release.digest, entry);
    });
    final folder = await _folder(app).create(recursive: true);
    final staging = await folder.createTemp('.pending-');
    try {
      await File('${staging.path}/app.zip').writeAsBytes(data, flush: true);
      await File(
        '${staging.path}/release.json',
      ).writeAsBytes(descriptor, flush: true);
      await staging.rename('${folder.path}/${release.version}');
    } finally {
      if (await staging.exists()) await staging.delete(recursive: true);
    }
    // Keep the last usable release even if its successor was quarantined.
    var kept = false;
    for (final version in versions) {
      final dir = Directory('${folder.path}/$version');
      if (!kept && !await File('${dir.path}/rejected').exists()) {
        kept = true;
      } else {
        await dir.delete(recursive: true);
      }
    }
  }
}
