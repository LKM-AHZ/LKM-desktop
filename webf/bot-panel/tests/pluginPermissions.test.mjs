import assert from 'node:assert/strict';
import test from 'node:test';
import { activePluginReview, confirmPluginPermissions } from '../src/components/extension/pluginPermissions.ts';

test('a stale dialog cannot approve the next plugin in the queue', async () => {
  const first = confirmPluginPermissions({ token: 'one' });
  const second = confirmPluginPermissions({ token: 'two' });
  const dialog = activePluginReview.value;
  assert.equal(dialog.review.token, 'one');
  dialog.decide(false);
  dialog.decide(true);
  assert.equal(await first, false);
  assert.equal(activePluginReview.value.review.token, 'two');
  activePluginReview.value.decide(true);
  assert.equal(await second, true);
  assert.equal(activePluginReview.value, undefined);
});
