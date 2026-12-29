import 'package:dio/dio.dart';

/// Certificate pinning is enforced by dart:io; browsers own their TLS stack.
HttpClientAdapter? createPinnedHttpClientAdapter(
  Map<String, List<String>> pinsByHost,
) => null;
