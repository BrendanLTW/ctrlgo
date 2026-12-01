import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['test/**/*.test.ts'],
    // Every file shares the one emulator database and clears it between
    // tests, so files run one at a time.
    fileParallelism: false,
    // The emulator is slower than a unit test.
    testTimeout: 15000,
    hookTimeout: 30000,
  },
});
