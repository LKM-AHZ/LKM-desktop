import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

Future<String>? _device;

/// Installation id shared by push registration and authenticated chat presence.
Future<String> chatDeviceId() => _device ??= _loadChatDeviceId();

Future<String> _loadChatDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  final old = prefs.getString('lkm_chat_device_id');
  if (old != null) return old;
  final value = const Uuid().v4();
  await prefs.setString('lkm_chat_device_id', value);
  return value;
}
