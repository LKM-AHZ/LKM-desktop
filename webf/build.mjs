import { fileURLToPath } from 'node:url';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { existsSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import {
  mkdtemp,
  readFile,
  writeFile,
  mkdir,
  readdir,
  rm,
  stat,
  unlink,
} from 'node:fs/promises';
import { build } from 'vite';
import vue from '@vitejs/plugin-vue';

const root = fileURLToPath(new URL('./', import.meta.url));
// A standalone release is built into a fresh directory, never into the
// bundled catalog (the full build removes stale HTML files).
const single = process.argv[2] === '--release-app';
const appId = single ? process.argv[3] : null;
const target = single ? path.resolve(process.argv[4] ?? '.') : path.join(root, '../assets/webf');
if (single && (!appId || existsSync(target))) {
  throw new Error('Expected --release-app <id> <new directory>');
}
const check = process.argv.includes('--check');
const apps = [];
const generated = new Map();
const escapeHtml = (value) => value.replace(/[&<>"']/g, (c) =>
  ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

async function collectFiles(dir, base = dir, out = new Map()) {
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      await collectFiles(full, base, out);
      continue;
    }
    const info = await stat(full);
    out.set(path.relative(base, full), info.size);
  }
  return out;
}

/**
 * 自带 Vite 工程的大型应用（如从 bot 面板迁入的 bot-panel）：
 * 保留代码分割，直接产出多文件目录。动态 import 必须保持懒执行——把全部
 * 路由/编辑器/图表塞进单 chunk 会让 Monaco、mermaid 在启动时立刻初始化，
 * 而 WebF 的 QuickJS 撑不住（还会让首屏体积翻倍）。
 */
async function buildEmbeddedApp(appDir, appId, targetDir) {
  const viteBin = path.join(appDir, 'node_modules/vite/bin/vite.js');
  if (!existsSync(viteBin)) {
    throw new Error(
      `${path.basename(appDir)} dependencies are missing; run pnpm --dir webf/${path.basename(appDir)} install`,
    );
  }
  const outDir = check
    ? await mkdtemp(path.join(tmpdir(), 'lkm-webf-'))
    : targetDir;
  try {
    execFileSync(process.execPath, [viteBin, 'build'], {
      cwd: appDir,
      env: { ...process.env, VITE_EMBEDDED: '1', VITE_OUT_DIR: outDir },
      stdio: 'inherit',
    });
    if (!existsSync(path.join(outDir, 'index.html'))) {
      throw new Error(`${appId} build did not produce index.html`);
    }
    if (!check) return;
    const expected = await collectFiles(outDir);
    const actual = await collectFiles(targetDir).catch(() => new Map());
    const stale = expected.size !== actual.size
      || [...expected].some(([name, size]) => actual.get(name) !== size);
    if (stale) {
      throw new Error(`${appId} assets are stale. Run pnpm --dir webf build`);
    }
  } finally {
    if (check) await rm(outDir, { recursive: true, force: true });
  }
}

for (const dir of (await readdir(root, { withFileTypes: true })).sort((a, b) => a.name.localeCompare(b.name))) {
  if (!dir.isDirectory() || dir.name === 'node_modules') continue;
  if (single && dir.name !== appId) continue;
  let source;
  try {
    source = await readFile(path.join(root, dir.name, 'manifest.json'), 'utf8');
  } catch (error) {
    if (error.code === 'ENOENT') continue;
    throw error;
  }
  const app = JSON.parse(source);
  const localized = (value) => value && typeof value === 'object' && !Array.isArray(value)
    && Object.keys(value).length > 0
    && Object.values(value).every((v) => typeof v === 'string' && v.length > 0);
  if (!/^[a-z][a-z0-9-]{0,63}$/.test(app.id) || app.id !== dir.name
      || app.apiVersion !== 1 || typeof app.version !== 'string' || !app.version
      || typeof app.icon !== 'string' || !app.icon
      || !localized(app.name) || !localized(app.description)
      || (app.requests !== undefined && (!app.requests || typeof app.requests !== 'object'
        || Array.isArray(app.requests)))) {
    throw new Error(`Invalid manifest: ${dir.name}`);
  }
  if (app.embedded !== undefined && typeof app.embedded !== 'boolean') {
    throw new Error(`Invalid manifest: ${dir.name}`);
  }
  if (app.permission !== undefined && (typeof app.permission !== 'string' || !app.permission)) {
    throw new Error(`Invalid manifest: ${dir.name}`);
  }
  if (app.panel !== undefined && typeof app.panel !== 'boolean') {
    throw new Error(`Invalid manifest: ${dir.name}`);
  }
  if (app.entry !== undefined && (typeof app.entry !== 'string' || !app.entry)) {
    throw new Error(`Invalid manifest: ${dir.name}`);
  }
  if (app.embedded && app.entry !== 'index.html') {
    throw new Error(`${dir.name} embedded app must declare entry: index.html`);
  }
  for (const request of Object.values(app.requests ?? {})) {
    if (!request || !['GET', 'POST', 'PUT', 'PATCH', 'DELETE'].includes(request.method)
        || typeof request.path !== 'string'
        || !/^\/[a-zA-Z0-9_-]+(?:\/[a-zA-Z0-9_-]+)*$/.test(request.path)) {
      throw new Error(`Invalid request declaration: ${dir.name}`);
    }
  }
  if (app.embedded) {
    apps.push(app);
    await buildEmbeddedApp(
      path.join(root, dir.name),
      app.id,
      path.join(target, app.id),
    );
    continue;
  }
  const entries = (await readdir(path.join(root, dir.name)))
    .filter((name) => /^main\.(ts|tsx|js|jsx)$/.test(name));
  if (entries.length !== 1) {
    throw new Error(`${app.id} must have exactly one main.ts, main.tsx, main.js or main.jsx entry`);
  }
  apps.push(app);
  const result = await build({
    configFile: false,
    root,
    plugins: [vue()],
    oxc: { jsx: { runtime: 'automatic', importSource: 'react' } },
    define: { 'process.env.NODE_ENV': JSON.stringify('production'),
      __VUE_OPTIONS_API__: false, __VUE_PROD_DEVTOOLS__: false,
      __VUE_PROD_HYDRATION_MISMATCH_DETAILS__: false },
    build: {
      write: false, target: 'es2018', cssCodeSplit: false,
      lib: { entry: path.join(root, dir.name, entries[0]),
        formats: ['iife'], name: 'LkmMiniApp' },
    },
  });
  const output = (Array.isArray(result) ? result[0] : result).output;
  const scripts = output.filter((item) => item.type === 'chunk');
  const styles = output.filter((item) => item.type === 'asset' && item.fileName.endsWith('.css'));
  if (scripts.length !== 1 || scripts[0].imports.length || scripts[0].dynamicImports.length
      || output.length !== scripts.length + styles.length) {
    throw new Error(`${app.id} must ship as one offline IIFE with inline resources`);
  }
  const title = escapeHtml(app.name['en-US'] ?? Object.values(app.name)[0]);
  const html = `<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${title}</title><style>${styles.map((item) => item.source).join('\n').replace(/<\/style/gi, '<\\/style')}</style></head><body><div id="app"></div><script>${scripts[0].code.replace(/<\/script/gi, '<\\/script')}</script></body></html>\n`;
  generated.set(`${app.id}.html`, html);
}
if (!apps.length) throw new Error('No official mini apps found');
generated.set('manifest.json', `${JSON.stringify({ apiVersion: 1, apps }, null, 2)}\n`);

await mkdir(target, { recursive: true });
for (const [filename, content] of generated) {
  if (check) {
    if (await readFile(path.join(target, filename), 'utf8') !== content) {
      throw new Error(`${filename} is stale. Run pnpm --dir webf build`);
    }
  } else {
    await writeFile(path.join(target, filename), content);
  }
}
for (const name of await readdir(target)) {
  if (name.endsWith('.html') && !generated.has(name)) {
    if (check) throw new Error(`Stale mini app asset: ${name}`);
    await unlink(path.join(target, name));
  }
}
console.log(`${apps.length} official mini apps ${check ? 'match source' : 'built'}`);
