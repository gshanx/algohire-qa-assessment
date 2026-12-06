import { expect, test } from '@playwright/test';

test.describe('Shady Meadows B&B high-priority flows', () => {
  test('TC-FN-001: default availability exposes bookable rooms', async ({ page }) => {
    await page.goto('/');

    await expect(page.getByRole('heading', { name: 'Check Availability & Book Your Stay' })).toBeVisible();
    await expect(page.getByRole('heading', { name: 'Our Rooms' })).toBeVisible();

    const bookNow = page.getByRole('link', { name: 'Book now', exact: true }).first();
    await expect(bookNow).toBeVisible();
    await expect(bookNow).toHaveAttribute('href', /\/reservation\/1\?checkin=\d{4}-\d{2}-\d{2}&checkout=\d{4}-\d{2}-\d{2}/);
  });

  test('TC-FN-005: selected room hands booking context to reservation page', async ({ page }) => {
    await page.goto('/');

    const singleRoomBookNow = page.getByRole('link', { name: 'Book now', exact: true }).first();
    await singleRoomBookNow.click();

    await expect(page).toHaveURL(/\/reservation\/1\?checkin=\d{4}-\d{2}-\d{2}&checkout=\d{4}-\d{2}-\d{2}/);
    await expect(page.getByRole('heading', { name: 'Single Room', exact: true })).toBeVisible();
  });

  test('TC-FN-009: authenticated admin can access room management', async ({ page }) => {
    const username = process.env.ADMIN_USERNAME;
    const password = process.env.ADMIN_PASSWORD;
    test.skip(!username || !password, 'Set ADMIN_USERNAME and ADMIN_PASSWORD in .env to run admin coverage.');

    await page.goto('/admin');
    await page.getByLabel('Username', { exact: true }).fill(username!);
    await page.getByLabel('Password', { exact: true }).fill(password!);
    await page.getByRole('button', { name: 'Login', exact: true }).click();

    await expect(page.getByRole('button', { name: 'Create', exact: true })).toBeVisible();
    await expect(page.getByLabel('WiFi', { exact: true })).toBeVisible();
    await expect(page.getByText('Room #', { exact: true })).toBeVisible();
  });
});
