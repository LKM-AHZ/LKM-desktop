import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    include: ["**/*.test.ts"],
    // bot-panel 是独立子工程：源码由它自己的 tsconfig/vite 管理，测试走 node --test。
    exclude: ["**/node_modules/**", "bot-panel/**"],
    environment: "node",
  },
});
