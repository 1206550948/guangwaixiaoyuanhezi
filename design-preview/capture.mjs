import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);

// 可选依赖：npm i -D playwright-core（或 playwright），也可用环境变量指定模块路径
function loadPlaywright() {
  const candidates = [process.env.PLAYWRIGHT_MODULE, 'playwright-core', 'playwright'].filter(Boolean);
  for (const name of candidates) {
    try {
      return require(name);
    } catch {
      // 尝试下一个候选
    }
  }
  throw new Error('未找到 playwright-core / playwright，请先执行 npm i -D playwright-core，或设置 PLAYWRIGHT_MODULE');
}

const { chromium } = loadPlaywright();
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const outDir = path.join(root, '设计稿');
fs.mkdirSync(outDir, { recursive: true });

const screens = [
  { key: 'home', file: '01-首页-设计稿.png' },
  { key: 'schedule', file: '02-课表-设计稿.png' },
  { key: 'study', file: '03-学习-设计稿.png' },
  { key: 'grades', file: '04-成绩-设计稿.png' },
  { key: 'campus', file: '05-校园-设计稿.png' },
  { key: 'settings', file: '06-设置-设计稿.png' },
  { key: 'home-dark', file: '07-深色首页-设计稿.png' }
];

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.json': 'application/json'
};

const server = http.createServer((request, response) => {
  const pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
  const file = path.resolve(root, pathname.replace(/^\/+/, ''));
  if (!file.startsWith(root + path.sep) || !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    response.writeHead(404).end('not found');
    return;
  }
  response.writeHead(200, {
    'Content-Type': mime[path.extname(file).toLowerCase()] || 'application/octet-stream',
    'Cache-Control': 'no-store'
  });
  fs.createReadStream(file).pipe(response);
});

await new Promise((resolve) => server.listen(8791, '127.0.0.1', resolve));
const browser = await chromium.launch({
  // 默认使用 playwright 自带 Chromium；需要指定本机 Chrome 时设置 CHROME_PATH
  executablePath: process.env.CHROME_PATH || undefined,
  headless: true
});
const context = await browser.newContext({
  viewport: { width: 393, height: 852 },
  deviceScaleFactor: 3,
  locale: 'zh-CN'
});
const page = await context.newPage();
const errors = [];
page.on('pageerror', (error) => errors.push(`PAGEERROR ${error.message}`));
page.on('console', (message) => {
  if (message.type() === 'error') errors.push(`CONSOLE ${message.text()}`);
});

for (const screen of screens) {
  await page.goto(`http://127.0.0.1:8791/design-preview/index.html?screen=${encodeURIComponent(screen.key)}`, {
    waitUntil: 'networkidle'
  });
  await page.evaluate(async () => {
    await document.fonts.ready;
    await Promise.all(Array.from(document.images).map((image) => image.decode().catch(() => {})));
  });
  await page.waitForTimeout(250);
  const output = path.join(outDir, screen.file);
  await page.screenshot({ path: output, type: 'png' });
  console.log('PREVIEW', screen.file);
}

console.log('PREVIEW_CAPTURE_DONE', JSON.stringify({ images: screens.length, errors }));
await browser.close();
server.close();
if (errors.length) process.exitCode = 1;
