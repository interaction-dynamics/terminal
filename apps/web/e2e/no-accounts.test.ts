import { expect, test } from '@playwright/test';

// The website has no accounts (specs/001-public-site-without-accounts, ADR 0053).
for (const path of ['/login', '/dashboard', '/admin', '/checkout', '/email', '/notifications']) {
  test(`should not serve ${path}`, async ({ page }) => {
    const response = await page.goto(path);

    expect(response?.status()).toBe(404);
  });
}
