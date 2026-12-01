import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['test/**/*.test.ts'],
    // The emulator is slower than a unit test.
    testTimeout: 15000,
    hookTimeout: 30000,
  },
});
