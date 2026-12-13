/**
 * 面板引导流程的「回跳地址」解析。
 *
 * 来源是路由 query 里的 `redirect`（登录 / 初始化完成后要回到的站内路径）。只接受
 * 站内绝对路径，拒绝 `//evil.com`、反斜杠与协议相对 URL，避免开放重定向；非法或缺省
 * 时退回当前路由，保证替换 / push 永远不会跳出面板。
 */
export function getPluginInstallReturnUrl(router, redirect) {
  const value = Array.isArray(redirect) ? redirect[0] : redirect;
  if (
    typeof value !== 'string' ||
    !value.startsWith('/') ||
    value.startsWith('//') ||
    value.includes('\\')
  ) {
    return router.currentRoute.value.fullPath;
  }
  return value;
}
