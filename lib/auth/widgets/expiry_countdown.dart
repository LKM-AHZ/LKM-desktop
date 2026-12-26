import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// Decodes the `exp` claim of a compact JWT without verifying it.
///
/// Display-only: the server still validates the token. Returns null when the
/// token is absent or malformed so callers can simply hide the countdown.
DateTime? jwtExpiry(String? token) {
  if (token == null) return null;
  final parts = token.split('.');
  if (parts.length < 2) return null;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final json = jsonDecode(payload);
    if (json is! Map) return null;
    final exp = json['exp'];
    if (exp is! num) return null;
    return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
  } catch (_) {
    return null;
  }
}

String formatRemaining(Duration remaining) {
  final total = remaining.inSeconds;
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

String expiryLabel(Duration remaining) => remaining == Duration.zero
    ? 'authFlow.expired'.tr()
    : 'authFlow.expiresIn'.tr(args: [formatRemaining(remaining)]);

/// Remaining time until [expiresAt], ticking once a second; null when there is
/// no expiry to show.
Duration? useRemainingUntil(DateTime? expiresAt) {
  final now = useState(DateTime.now());
  useEffect(() {
    if (expiresAt == null) return null;
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      now.value = DateTime.now();
    });
    return timer.cancel;
  }, [expiresAt]);
  if (expiresAt == null) return null;
  final left = expiresAt.difference(now.value);
  return left.isNegative ? Duration.zero : left;
}

class ExpiryCountdown extends StatefulWidget {
  const ExpiryCountdown({
    super.key,
    required this.expiresAt,
    this.style,
    this.errorColor,
  });

  final DateTime expiresAt;
  final TextStyle? style;
  final Color? errorColor;

  @override
  State<ExpiryCountdown> createState() => _ExpiryCountdownState();
}

class _ExpiryCountdownState extends State<ExpiryCountdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = _timeLeft();
    _start();
  }

  @override
  void didUpdateWidget(covariant ExpiryCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _timer?.cancel();
      _remaining = _timeLeft();
      _start();
    }
  }

  Duration _timeLeft() {
    final left = widget.expiresAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  void _start() {
    if (_remaining == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _timeLeft());
      if (_remaining == Duration.zero) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expired = _remaining == Duration.zero;
    final base = widget.style ?? const TextStyle();
    return Text(
      expiryLabel(_remaining),
      textAlign: TextAlign.center,
      style: expired && widget.errorColor != null
          ? base.copyWith(color: widget.errorColor)
          : base,
    );
  }
}
