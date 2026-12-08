import 'dart:ui_web' as ui_web;

/// Flutter Web 下把 asset key 映射成可被 iframe `src` 直接请求的 URL。
String miniAppAssetUrl(String asset) => ui_web.assetManager.getAssetUrl(asset);
