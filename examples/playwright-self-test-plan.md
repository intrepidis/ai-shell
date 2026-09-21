# Playwright self-test plan

## Goal

Provide reusable OpenCode skills and commands for setting up real-browser end-to-end testing in existing NodeJS/Vite portals, and for verifying portal UI changes with Playwright. This build does not implement the Tagmem test or a Tagmem test harness.

## Installation

Install Playwright in the scratch directory `/tmp/pw-bootstrap`, not in `ai-shell`:

```bash
mkdir -p /tmp/pw-bootstrap
cd /tmp/pw-bootstrap
npm init -y
npm i -D @playwright/test
npx playwright install --with-deps chromium
npx playwright --version
```

The browser uses the shared `~/.cache/ms-playwright` cache. Do not set a divergent `PLAYWRIGHT_BROWSERS_PATH`. There is no committed browser harness and no `ai-shell/browser-test/` directory.

## Generic skills

### `project-playwright-setup`

```yaml
---
name: project-playwright-setup
description: Sets up an existing NodeJS/Vite portal project for real-browser end-to-end testing with Playwright. Use when asked to add Playwright to a project, create playwright.config.ts, wire an e2e suite, configure a webServer for the dev server, add a test:e2e script, or set up authenticated browser testing via a test-only bypass or Google storageState capture.
---
```

The setup workflow reads `package.json` scripts and `vite.config.ts` (`server.port`), installs `@playwright/test`, creates `tests/e2e/`, adds `test:e2e`, and writes this configuration shape with the project's port substituted for `5670` when needed:

```ts
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './tests/e2e',
  timeout: 30_000,
  expect: { timeout: 5_000 },
  fullyParallel: false,
  retries: 0,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: 'http://localhost:5670',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
    ...(process.env.PW_STORAGE_STATE ? { storageState: process.env.PW_STORAGE_STATE } : {}),
  },
  webServer: {
    command: 'npm run dev',
    url: 'http://localhost:5670',
    reuseExistingServer: true,
    timeout: 120_000,
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
});
```

Authentication defaults to a test-only bypass guarded by `import.meta.env.DEV`, with `VITE_E2E_BYPASS_AUTH=1` supplied through `webServer.env` or an inline development command. Tagmem's gate is in `src/ui/render.ts`. For a specific case that the bypass cannot reproduce, capture and reuse a real Google session:

```bash
npx playwright codegen --save-storage=tests/e2e/.auth/google.json https://<portal-url>
PW_STORAGE_STATE=tests/e2e/.auth/google.json npm run test:e2e
```

The `tests/e2e/.auth/*.json` files are secrets and credentials. Add `tests/e2e/.auth/` to `.gitignore` and never commit them.

### `local-portal-selftest`

```yaml
---
name: local-portal-selftest
description: Verifies a code change in a running local NodeJS/Vite portal using a real Playwright browser. Use when asked to verify a UI change in a real browser, test drag or resize behavior, run e2e checks against a local portal, confirm a portal edit works end-to-end, or after finishing a UI change that the user should test themselves.
---
```

It confirms setup first, starts the configured `webServer`, drives a real browser with real interactions, asserts an observable DOM/style/geometry change, retains traces and screenshots on failure, stops the server and cleans temporary artifacts, then asks the user to test the running portal with its URL/port and steps.

## Configuration and agent wiring

The two commands are wired in the generic OpenCode `opencode.json` as `/project-playwright-setup` and `/local-portal-selftest`. The `test` and `build` agents must load the self-test skill for UI, drag, resize, and end-to-end work; `build` must run it before declaring a UI change complete. The `manage` agent routes browser verification to `test` or `build`, and runs setup first when a project is not Playwright-enabled. `ai-shell/AGENTS.md` points to both generic skills and explicitly keeps the harness out of this repository.

## Hard rules

- Use Playwright, never Selenium or Puppeteer.
- Test a real running application in a real browser; never mock or parse internals for UI verification.
- Install as root without `sudo`; root is already active.
- Return ownership of all files and caches written under the user's home with the repository ownership script.
- Treat `storageState` files as secrets and never commit them.
- Keep the development port at `5670` unless the target project declares another port.
- Never create `ai-shell/browser-test/`.

## Risks and known constraints

Tagmem has no drag behavior today, so the browser drag assertion belongs to the follow-on plan. Authentication may be blocked by the GIS (Google Identity Services) gate, in which case the test-only bypass is the default and a real `storageState` capture is the alternative. Port `5670` must match the target development server.

## Verification checklist

- `npx playwright --version` reports the installed version.
- `opencode.json` parses as valid JSON.
- Both commands exist and both skill frontmatter blocks have matching names and descriptions shorter than 1024 characters.
- `agents/manage.md` contains the browser routing line, and `agents/test.md` and `agents/build.md` contain the UI verification section.
- The home ownership check finds no unexpected root-owned files outside the Playwright cache.
- `ai-shell/browser-test/` does not exist.

## Final follow-on Tagmem plan outline

1. Inspect the Tagmem stack and development port.
2. Add `@playwright/test`, a Playwright configuration, and `tests/e2e`.
3. Implement a draggable note-pane border using a `data-resize-handle` and pointer drag, with clamping in `workspace.ts` inside `createSplitNode`.
4. Add an end-to-end spec supporting both the test-only bypass and real Google `storageState` modes.
5. Drag the divider by `+120px` and assert the pane width delta.
6. Run `test:e2e` against the real portal.
7. Return ownership for all files and caches written by the work.
