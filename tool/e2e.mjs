// Real-browser check of Organiser, in its own headless Chrome (never the shared ones).
// node tool/e2e.mjs <base-url> <out-dir>
// Signs up, makes a workspace and a project, adds a task, moves it on the board,
// edits it on its own page, sees it in My tasks and the list view, deletes it,
// checks Tab focus and text selection, signs out; screenshots on the way.
import { createRequire } from 'module';
import fs from 'fs';
const puppeteer = createRequire('/home/sigmadev/browser-agent/package.json')('puppeteer-core');
const [base, outDir] = process.argv.slice(2);
fs.mkdirSync(outDir, { recursive: true });
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const log = (...parts) => console.log(new Date().toISOString().slice(11, 19), ...parts);
const browser = await puppeteer.launch({
  executablePath: '/usr/bin/google-chrome',
  headless: 'new',
  userDataDir: process.env.CHROME_DIR,
  args: ['--no-first-run', '--no-default-browser-check', '--remote-debugging-port=0'],
});
const page = await browser.newPage();
const errors = [];
page.on('pageerror', (error) => errors.push('pageerror ' + String(error.message || error).slice(0, 200)));
page.on('console', (message) => { if (message.type() === 'error') errors.push(message.text().slice(0, 200)); });
await page.setViewport({ width: 1366, height: 900 });

async function waitForApp() {
  for (let attempt = 0; attempt < 160; attempt++) {
    if (await page.evaluate(() => !!document.querySelector('flutter-view flt-semantics, flt-semantics-host flt-semantics')).catch(() => false)) break;
    await sleep(250);
  }
  await sleep(1500);
}
async function nodes() {
  return page.evaluate(() => [...document.querySelectorAll('flt-semantics, input, textarea')].map((element) => {
    const box = element.getBoundingClientRect();
    return { tag: element.tagName, role: element.getAttribute('role') || '', label: (element.getAttribute('aria-label') || '').trim(), text: (element.tagName === 'INPUT' || element.tagName === 'TEXTAREA') ? '' : (element.innerText || '').trim().slice(0, 120), x: box.x + box.width / 2, y: box.y + box.height / 2, w: box.width, h: box.height };
  }).filter((node) => node.w > 2 && node.h > 2));
}
async function find(match, { scroll = true } = {}) {
  for (let attempt = 0; attempt < 40; attempt++) {
    const all = await nodes();
    const hit = all.filter((node) => (typeof match === 'string' ? (node.label === match || node.text === match) : (match.test(node.label) || match.test(node.text))))
      .sort((first, second) => first.w * first.h - second.w * second.h)[0];
    if (hit) {
      if (scroll && (hit.y < 60 || hit.y > 860)) { await page.mouse.move(683, 450); await page.mouse.wheel({ deltaY: hit.y - 450 }); await sleep(600); continue; }
      return hit;
    }
    await sleep(250);
  }
  throw new Error('not found: ' + match);
}
async function tap(match) { const node = await find(match); await page.mouse.click(node.x, node.y); await sleep(900); return node; }
async function field(labelMatch) {
  for (let attempt = 0; attempt < 40; attempt++) {
    const inputs = (await nodes()).filter((node) => node.tag === 'INPUT' || node.tag === 'TEXTAREA');
    const hit = inputs.find((node) => (typeof labelMatch === 'string' ? node.label === labelMatch : labelMatch.test(node.label)));
    if (hit) {
      if (hit.y < 60 || hit.y > 860) { await page.mouse.move(683, 450); await page.mouse.wheel({ deltaY: hit.y - 450 }); await sleep(600); continue; }
      return hit;
    }
    await sleep(250);
  }
  throw new Error('no field: ' + labelMatch + ' have: ' + (await nodes()).filter((node) => node.tag === 'INPUT' || node.tag === 'TEXTAREA').map((node) => node.label).join(' | '));
}
async function type(labelMatch, text, { clear = false } = {}) {
  const box = await field(labelMatch);
  await page.mouse.click(box.x, box.y); await sleep(400);
  if (clear) { await page.keyboard.down('Control'); await page.keyboard.press('KeyA'); await page.keyboard.up('Control'); await page.keyboard.press('Backspace'); }
  await page.keyboard.type(text, { delay: 25 }); await sleep(400);
}
async function hasText(match) { try { await find(match, { scroll: false }); return true; } catch { return false; } }
async function go(path) { await page.goto(base + path, { waitUntil: 'domcontentloaded', timeout: 60000 }); await waitForApp(); }
async function shot(name) { await page.screenshot({ path: `${outDir}/${name}.png`, fullPage: false }); }
const checks = [];
function check(name, ok, detail = '') { checks.push({ name, ok: !!ok, detail }); log(ok ? 'PASS' : 'FAIL', name, detail); }

const email = `organiser-check-${Date.now()}@example.com`;
const password = 'Organiser-check-2026!';
try {
  await go('/');
  check('home renders, app took over', await hasText(/Plan the week on one board/));
  await shot('flow-01-home');

  await go('/sign-up');
  const signUpInputs = (await nodes()).filter((node) => node.tag === 'INPUT').map((node) => node.label);
  log('sign-up fields', signUpInputs.join(' | '));
  if (signUpInputs.some((label) => /name/i.test(label))) await type(/name/i, 'Check Person');
  await type(/e-?mail/i, email);
  const passwordFields = (await nodes()).filter((node) => node.tag === 'INPUT' && /password/i.test(node.label));
  for (const each of passwordFields) { await page.mouse.click(each.x, each.y); await sleep(300); await page.keyboard.type(password, { delay: 20 }); }
  await shot('flow-02-signup');
  await tap(/^(Sign up|Create account|Create your account)$/i);
  await sleep(4000);
  log('after sign-up', page.url());

  await go('/workspaces');
  check('signed in: workspaces page opens', await hasText('Workspaces'), page.url());
  await type('Workspace name', 'Launch team');
  await tap('Start workspace');
  await sleep(3000);
  check('workspace created and opened', /\/workspaces\/.+/.test(page.url()) && await hasText('Launch team'), page.url());
  const code = (await nodes()).find((node) => /^Join code /.test(node.label));
  check('join code shown', !!code, code?.label);
  await tap('Rename workspace');
  await type('Workspace name', 'Launch crew', { clear: true });
  await tap('Save name');
  await sleep(1500);
  check('workspace renamed', await hasText('Launch crew'));
  await type('Project name', 'Website relaunch');
  await tap('Create project');
  await sleep(3500);
  check('project created and opened', /\/projects\/.+/.test(page.url()) && await hasText('Website relaunch'), page.url());

  await type('Task title', 'Write the launch post');
  await tap(/^Due: Today/);
  await tap(/^Who has it: Me/);
  await tap('Add task');
  await sleep(2500);
  check('task added to To do', await hasText('Write the launch post'));
  await shot('flow-03-board');
  await tap(/^Start$/);
  await sleep(2000);
  check('task moved to Doing (Back to To do offered)', await hasText('Back to To do'));
  await tap(/^View: List/);
  await sleep(1000);
  check('list view shows the task', await hasText('Write the launch post') && await hasText(/tasks? shown/));
  await tap(/^Show due: Overdue/);
  check('due filter hides it', !(await hasText('Write the launch post')));
  await tap(/^Show due: Today/);
  check('today filter shows it', await hasText('Write the launch post'));
  await shot('flow-04-list');

  await tap(/^Open task Write the launch post/);
  await sleep(3000);
  check('task page has its own URL', /\/tasks\/.+/.test(page.url()), page.url());
  await type('Title', 'Write and send the launch post', { clear: true });
  await type('Notes', 'Two paragraphs and the link.');
  await tap(/^Priority: Urgent/);
  await tap('Save task');
  await sleep(2500);
  check('task saved', await hasText('Saved.'));
  const taskUrl = page.url();
  await shot('flow-05-task');

  await go('/today');
  check('My tasks shows it under Today', await hasText('Write and send the launch post') && await hasText(/^Today \(1\)$/));
  await shot('flow-06-today');

  // Tab moves focus between controls.
  await page.keyboard.press('Tab'); await sleep(300);
  const first = await page.evaluate(() => document.activeElement?.getAttribute('aria-label') || document.activeElement?.tagName);
  await page.keyboard.press('Tab'); await sleep(300);
  const second = await page.evaluate(() => document.activeElement?.getAttribute('aria-label') || document.activeElement?.tagName);
  check('Tab moves focus', first !== second && second && second !== 'BODY', `${first} -> ${second}`);

  await page.goto(taskUrl, { waitUntil: 'domcontentloaded' }); await waitForApp();
  await tap('Delete task');
  await tap('Yes, delete it');
  await sleep(3000);
  check('task deleted, back on the project', /\/projects\/.+/.test(page.url()) && !(await hasText(/Write and send the launch post/)), page.url());

  await go('/');
  await tap(/^Sign out$/).catch(async () => { await tap(/^Menu$/); await tap(/^Sign out$/); });
  await sleep(2000);
  await go('/workspaces');
  check('signed out: workspaces sends to sign in', /\/login/.test(page.url()), page.url());

  // Text selection on the server-rendered document (before Flutter) and after takeover.
  await page.goto(base + '/privacy', { waitUntil: 'domcontentloaded' }); await waitForApp();
  const selected = await page.evaluate(() => { const selection = window.getSelection(); selection.removeAllRanges(); const range = document.createRange(); range.selectNodeContents(document.body); selection.addRange(range); return selection.toString().length; });
  check('privacy text selectable', selected > 200, `${selected} chars`);
} catch (error) {
  check('flow ran to the end', false, String(error).slice(0, 300));
  await shot('flow-error').catch(() => {});
}
log('console errors', JSON.stringify(errors.filter((error) => !/favicon|status of 40[134]/.test(error)).slice(0, 10)));
log('account used', email);
await browser.close();
const failed = checks.filter((each) => !each.ok);
log(`${checks.length - failed.length}/${checks.length} checks passed`);
process.exit(failed.length ? 1 : 0);
