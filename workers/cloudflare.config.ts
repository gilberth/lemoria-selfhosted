import { bindings, defineConfig } from "cf/config";
export default defineConfig({
  worker: {
    name: "lemoria-workers",
    entrypoint: "./src/index.mjs",
    compatibilityDate: "2026-12-01",
    env: {
      DB: bindings.d1({ id: "REPLACE_WITH_D1_DATABASE_ID" }),
      MCP_TOKEN: bindings.secret(),
    },
  },
});
