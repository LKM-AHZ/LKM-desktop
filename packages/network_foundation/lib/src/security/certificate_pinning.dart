import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:logging/logging.dart';

import '../relay/relay_connection.dart';

/// The configured certificate pins for [host], or null when [host] is not
/// pinned.
///
/// Host comparison is case-insensitive. An entry with no pins is treated as
/// absent, so a host can be left out of the map to stop pinning it.
List<String>? certificatePinsForHost(
  Map<String, List<String>> pinsByHost,
  String host,
) {
  if (pinsByHost.isEmpty) return null;
  final normalized = host.trim().toLowerCase();
  if (normalized.isEmpty) return null;
  for (final entry in pinsByHost.entries) {
    if (entry.key.trim().toLowerCase() == normalized) {
      return entry.value.isEmpty ? null : entry.value;
    }
  }
  return null;
}

/// Returns the DER-encoded `SubjectPublicKeyInfo` of [certificateDer].
///
/// Only the fields needed to reach the public key are parsed, so the runtime
/// keeps its dependency surface small: dart:io still performs the chain and
/// hostname validation, and pinning is checked after the TLS handshake.
Uint8List extractSubjectPublicKeyInfoDer(Uint8List certificateDer) {
  final certificate = _readDerElement(certificateDer, 0);
  if (certificate.tag != 0x30) {
    throw const FormatException('X.509 certificate is not a DER sequence.');
  }

  final tbsCertificate = _readDerElement(
    certificateDer,
    certificate.valueStart,
  );
  if (tbsCertificate.tag != 0x30) {
    throw const FormatException('X.509 tbsCertificate is not a DER sequence.');
  }

  var offset = tbsCertificate.valueStart;
  final first = _readDerElement(certificateDer, offset);
  if (first.tag == 0xa0) {
    offset = first.end;
  }
  // serialNumber, signature, issuer, validity, subject.
  for (var field = 0; field < 5; field++) {
    offset = _readDerElement(certificateDer, offset).end;
  }

  final spki = _readDerElement(certificateDer, offset);
  if (spki.tag != 0x30) {
    throw const FormatException(
      'X.509 SubjectPublicKeyInfo is not a sequence.',
    );
  }
  return Uint8List.sublistView(certificateDer, spki.start, spki.end);
}

/// Computes the pin for a certificate's public key.
///
/// The format is the HPKP-style `sha256/<base64>` digest of the certificate's
/// DER-encoded `SubjectPublicKeyInfo`. Pinning the key rather than the whole
/// certificate keeps the pin valid when the certificate is renewed with the
/// same key pair.
String certificateSpkiPin(Uint8List certificateDer) {
  final spki = extractSubjectPublicKeyInfoDer(certificateDer);
  return 'sha256/${base64.encode(sha256.convert(spki).bytes)}';
}

/// Whether [certificate] matches any pin in [pins].
bool certificateMatchesPins(X509Certificate certificate, List<String> pins) {
  if (pins.isEmpty) return false;
  final actual = certificateSpkiPin(certificate.der);
  return pins.any((pin) => pin == actual);
}

class _DerElement {
  final int tag;
  final int start;
  final int valueStart;
  final int end;

  const _DerElement(this.tag, this.start, this.valueStart, this.end);
}

_DerElement _readDerElement(Uint8List der, int offset) {
  if (offset < 0 || offset >= der.length) {
    throw const FormatException('Unexpected end of DER data.');
  }
  final start = offset;
  final tag = der[offset++];
  if (offset >= der.length) {
    throw const FormatException('Truncated DER length.');
  }
  var length = der[offset++];
  if ((length & 0x80) != 0) {
    final count = length & 0x7f;
    if (count == 0 || count > 4 || offset + count > der.length) {
      throw const FormatException('Unsupported DER length.');
    }
    length = 0;
    for (var i = 0; i < count; i++) {
      length = (length << 8) | der[offset++];
    }
  }
  final end = offset + length;
  if (end > der.length) {
    throw const FormatException('DER element extends past the input.');
  }
  return _DerElement(tag, start, offset, end);
}

/// Wraps [inner] so HTTPS connections to hosts in [pinsByHost] only succeed
/// when the peer certificate matches one of their pins.
///
/// Certificate chain and hostname verification stay with [inner]. The pin is
/// checked on the TLS socket it returns, after the handshake, which keeps this
/// layer composable with the IP override and relay factories.
NetworkConnectionFactory pinNetworkConnectionFactory({
  required NetworkConnectionFactory inner,
  required Map<String, List<String>> pinsByHost,
}) {
  if (pinsByHost.isEmpty) return inner;

  return (uri, proxyHost, proxyPort) async {
    final pins = uri.scheme.toLowerCase() == 'https'
        ? certificatePinsForHost(pinsByHost, uri.host)
        : null;
    final innerTask = await inner(uri, proxyHost, proxyPort);
    if (pins == null) return innerTask;

    Socket? resolved;
    final verified = () async {
      try {
        final socket = await innerTask.socket;
        resolved = socket;
        if (socket is! SecureSocket) {
          throw HandshakeException(
            'Certificate pinning requires a TLS connection for ${uri.host}.',
          );
        }
        final certificate = socket.peerCertificate;
        if (certificate == null || !certificateMatchesPins(certificate, pins)) {
          Logger.root.warning(
            '[pinning] Rejected certificate for ${uri.host}: '
            '${certificate == null ? 'no leaf certificate' : 'pin mismatch'} '
            '(subject=${certificate?.subject}, issuer=${certificate?.issuer})',
          );
          throw HandshakeException('Certificate pin mismatch for ${uri.host}.');
        }
        return socket;
      } catch (_) {
        resolved?.destroy();
        rethrow;
      }
    }();

    return ConnectionTask.fromSocket(verified, () {
      innerTask.cancel();
      resolved?.destroy();
      verified.ignore();
    });
  };
}
