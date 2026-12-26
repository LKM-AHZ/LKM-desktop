import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:island/auth/widgets/expiry_countdown.dart';

void main() {
  test('jwtExpiry reads exp claim without verifying signature', () {
    final payload = base64Url
        .encode(utf8.encode(jsonEncode({'exp': 1700000000})))
        .replaceAll('=', '');
    expect(
      jwtExpiry('header.$payload.signature'),
      DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true),
    );
  });

  test('jwtExpiry returns null for malformed tokens', () {
    expect(jwtExpiry(null), isNull);
    expect(jwtExpiry('not-a-jwt'), isNull);
    expect(jwtExpiry('a.b.c'), isNull);
  });

  test('formatRemaining renders m:ss', () {
    expect(formatRemaining(const Duration(minutes: 9, seconds: 5)), '9:05');
    expect(formatRemaining(Duration.zero), '0:00');
  });
}
