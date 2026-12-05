import { expect, test } from '@playwright/test';
import { checkA11y, injectAxe } from 'axe-playwright';

for (const colorScheme of ['light', 'dark'] as const) {
  test(`should not have accessibility violations in ${colorScheme} mode`, async ({ page }) => {
    // Reduced motion puts every element in its final, opaque state: axe misreads the
    // contrast of text that is still fading in (the hero) or out (the app pictures' loops).
    await page.emulateMedia({ colorScheme, reducedMotion: 'reduce' });
    // Start from the index page (the baseURL is set via the webServer in the playwright.config.ts)
    await page.goto('/');

    await expect(page.locator('h1')).toHaveCSS('opacity', '1');
    await expect(page.locator('.enter-window')).toHaveCSS('opacity', '1');

    await injectAxe(page);

    await checkA11y(page, undefined, {
      detailedReport: true,
      detailedReportOptions: { html: true },
    });
  });
}
