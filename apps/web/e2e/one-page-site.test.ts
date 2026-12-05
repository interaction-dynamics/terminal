import { expect, test } from '@playwright/test';

// The website is one page (specs/002-one-page-website, ADR 0056).
for (const path of ['/blog', '/legal', '/translations']) {
  test(`should not serve ${path}`, async ({ page }) => {
    const response = await page.goto(path);

    expect(response?.status()).toBe(404);
  });
}

for (const section of ['faq', 'pricing']) {
  test(`should send /${section} to its part of the home page`, async ({ page }) => {
    await page.goto(`/${section}`);

    await expect(page).toHaveURL(new RegExp(`/#${section}$`));
    await expect(page.locator(`#${section}`)).toBeVisible();
  });
}

test('should answer a question in the FAQ part of the home page', async ({ page }) => {
  await page.goto('/');

  await page.getByRole('button', { name: 'Is Zeph free?' }).click();

  await expect(page.getByText('Zeph is free and open source under the MIT licence')).toBeVisible();
});

test('should show the page in English with no language switcher', async ({ browser, baseURL }) => {
  const context = await browser.newContext({ locale: 'fr-FR', baseURL });
  await context.addCookies([{ name: 'next_locale', value: 'fr', url: baseURL }]);
  const page = await context.newPage();

  await page.goto('/');

  await expect(page.locator('html')).toHaveAttribute('lang', 'en');
  await expect(page.getByRole('button', { name: 'Change language' })).toHaveCount(0);
  await context.close();
});
