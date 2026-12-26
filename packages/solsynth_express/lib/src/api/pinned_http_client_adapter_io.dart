import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:logging/logging.dart';
import 'package:solar_network_foundation/solar_network_foundation.dart';

/// An IO adapter that checks the leaf certificate against [pinsByHost] after
/// dart:io has validated the chain and hostname.
HttpClientAdapter createPinnedHttpClientAdapter(
  Map<String, List<String>> pinsByHost,
) {
  return IOHttpClientAdapter(
    validateCertificate: (certificate, host, port) {
      final pins = certificatePinsForHost(pinsByHost, host);
      if (pins == null) return true;
      if (certificate == null || !certificateMatchesPins(certificate, pins)) {
        Logger.root.warning(
          '[pinning] Rejected certificate for $host: '
          '${certificate == null ? 'no leaf certificate' : 'pin mismatch'} '
          '(subject=${certificate?.subject}, issuer=${certificate?.issuer})',
        );
        return false;
      }
      return true;
    },
  );
}
