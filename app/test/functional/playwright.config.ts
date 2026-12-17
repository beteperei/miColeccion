import { defineConfig, devices } from '@playwright/test';
import { BASE_URL } from './config';

export default defineConfig({
  testDir: './tests',
  workers: 1, // el reset afecta a toda la base de datos
  fullyParallel: false,
  retries: 0,
  outputDir: './reportes/evidencias',
  reporter: [
    ['list'],
    ['junit', { outputFile: 'reportes/resultados.xml' }],
    ['html', { outputFolder: 'reportes/html', open: 'never' }],
  ],
  use: {
    baseURL: BASE_URL,
    // run-tests.sh pide capturas también de los casos aprobados.
    screenshot: process.env.SCREENSHOTS === 'on' ? 'on' : 'only-on-failure',
    trace: 'retain-on-failure',
  },
  projects: [
    {
      name: 'chromium-desktop',
      use: { ...devices['Desktop Chrome'], viewport: { width: 1920, height: 1080 } },
    },
    {
      name: 'chromium-movil',
      // Los casos @viewport fijan su propia ventana: se ejecutan una sola vez.
      // Los casos de regresión @solo-escritorio (no @smoke) corren solo en 1920x1080.
      grepInvert: /@viewport|@solo-escritorio/,
      use: { ...devices['Desktop Chrome'], viewport: { width: 375, height: 812 } },
    },
  ],
});
