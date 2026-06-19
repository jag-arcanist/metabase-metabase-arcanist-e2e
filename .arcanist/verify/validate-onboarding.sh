#!/usr/bin/env bash
set -euo pipefail

test -f .arcanist.json
test -f ARCANIST.md
test -x .arcanist/setup.sh
test -f scripts/arcanist-auth.mjs
test -x scripts/arcanist-runtime-start.sh
test -x scripts/arcanist-runtime-test.sh

bash -n .arcanist/setup.sh
bash -n .arcanist/verify/validate-onboarding.sh
bash -n scripts/arcanist-runtime-start.sh
bash -n scripts/arcanist-runtime-test.sh
node --check scripts/arcanist-auth.mjs

docker compose -f docker-compose.arcanist.yml config >/dev/null

node <<'EOF'
const fs = require("node:fs");
const path = require("node:path");

function fail(message) {
  throw new Error(message);
}

function assert(condition, message) {
  if (!condition) {
    fail(message);
  }
}

function exists(filePath) {
  return fs.existsSync(path.resolve(filePath));
}

const config = JSON.parse(fs.readFileSync(".arcanist.json", "utf8"));
const topLevelKeys = Object.keys(config).sort();
assert(
  JSON.stringify(topLevelKeys) === JSON.stringify(["appRuntime", "pr", "verify"]),
  `unexpected top-level keys: ${topLevelKeys.join(", ")}`
);

const runtime = config.appRuntime;
assert(runtime.kind === "web", "appRuntime.kind must be 'web'");
assert(runtime.runner === "docker", "appRuntime.runner must be 'docker'");
assert(runtime.entry?.type === "compose", "appRuntime.entry.type must be 'compose'");
assert(Array.isArray(runtime.entry?.files) && runtime.entry.files.length > 0, "compose entry must list files");
runtime.entry.files.forEach((file) => assert(exists(file), `missing compose file: ${file}`));
assert(exists("scripts/arcanist-auth.mjs"), "missing auth script");
assert(runtime.auth?.command === "node scripts/arcanist-auth.mjs", "unexpected auth command");
assert(runtime.auth?.validatePath === "/browse/databases", "unexpected auth validatePath");
assert(runtime.url?.hostPort === 3100, "unexpected app hostPort");
assert(runtime.portMapping?.containerPort === 3000, "unexpected containerPort");
assert(typeof runtime.ready?.timeoutSeconds === "number" && runtime.ready.timeoutSeconds >= 60, "ready.timeoutSeconds must be set");

const verify = config.verify?.test;
assert(verify && typeof verify === "object", "verify.test must be an object");
assert(verify.command === "bash .arcanist/verify/validate-onboarding.sh", "unexpected default verify command");
assert(Array.isArray(verify.rules) && verify.rules.length > 0, "verify.test.rules must be non-empty");
assert(
  verify.rules.some((rule) => Array.isArray(rule.paths) && rule.paths.includes(".arcanist/**")),
  "verify rules must include a .arcanist/** path"
);

const pr = config.pr;
assert(pr?.templatePath === ".github/PULL_REQUEST_TEMPLATE.md", "unexpected PR template path");
assert(exists(pr.templatePath), "PR template file must exist");
EOF
