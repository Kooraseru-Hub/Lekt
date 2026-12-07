"use strict";
const test = require("node:test");
const {execFileSync} = require("node:child_process");
const {join} = require("node:path");

test("Lekt truth tables and word operations", () => {
    const lute = join("dependencies", "managed", "bin", "lute", process.platform === "win32" ? "lute.exe" : "lute");
    execFileSync(lute, ["run", "tests/ci/fixtures/lekt.luau"], {stdio: "inherit", timeout: 30000});
});
