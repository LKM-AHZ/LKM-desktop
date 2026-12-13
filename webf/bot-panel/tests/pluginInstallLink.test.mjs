import assert from 'node:assert/strict';
import test from 'node:test';

import { getPluginInstallReturnUrl } from '../src/utils/pluginInstallLink.mjs';

const router = { currentRoute: { value: { fullPath: '/welcome?tab=guide' } } };

test('站内路径原样返回，包括 query 与数组形态', () => {
  assert.equal(getPluginInstallReturnUrl(router, '/extension'), '/extension');
  assert.equal(getPluginInstallReturnUrl(router, '/chat?session=1'), '/chat?session=1');
  assert.equal(getPluginInstallReturnUrl(router, ['/platform']), '/platform');
});

test('非站内或非法值退回当前路由', () => {
  for (const bad of [undefined, null, '', 'extension', 'https://evil.example', '//evil.example', '/\\evil.example', 42, ['//evil.example']]) {
    assert.equal(getPluginInstallReturnUrl(router, bad), '/welcome?tab=guide');
  }
});
