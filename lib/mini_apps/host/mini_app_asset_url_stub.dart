/// 原生端直接使用 asset key；WebF 宿主自己把 `assets:///` 解析到 rootBundle。
String miniAppAssetUrl(String asset) => asset;
