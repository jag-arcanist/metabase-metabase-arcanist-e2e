#!/usr/bin/env node

import fs from "node:fs";

const baseUrl = process.env.ARCANIST_BASE_URL;
const authStatePath = process.env.ARCANIST_AUTH_STATE_PATH;
const email = "arcanist-admin@example.com";
const password = "Arcanist-setup-123";

if (!baseUrl) {
  throw new Error("ARCANIST_BASE_URL is required");
}

if (!authStatePath) {
  throw new Error("ARCANIST_AUTH_STATE_PATH is required");
}

function must(condition, message) {
  if (!condition) {
    throw new Error(message);
  }
}

function getCookieValue(headers, cookieName) {
  for (const header of headers.getSetCookie()) {
    const match = header.match(new RegExp(`(?:^|,\\s*)${cookieName}=([^;]+)`));
    if (match) {
      return match[1];
    }
  }

  return null;
}

async function jsonFetch(path, options = {}) {
  const response = await fetch(new URL(path, baseUrl), {
    ...options,
    headers: {
      "content-type": "application/json",
      ...(options.headers ?? {}),
    },
  });

  let body = null;
  const contentType = response.headers.get("content-type") ?? "";
  if (contentType.includes("application/json")) {
    body = await response.json();
  } else {
    body = await response.text();
  }

  return { response, body };
}

const properties = await jsonFetch("/api/session/properties");
must(properties.response.ok, `failed to fetch session properties: ${properties.response.status}`);

let sessionId = null;

if (properties.body?.["setup-token"]) {
  const setup = await jsonFetch("/api/setup", {
    method: "POST",
    body: JSON.stringify({
      token: properties.body["setup-token"],
      user: {
        email,
        password,
        first_name: "Arcanist",
        last_name: "Admin",
      },
      prefs: {
        site_name: "Metabase",
        site_locale: "en",
      },
    }),
  });

  must(setup.response.ok, `setup failed: ${setup.response.status}`);
  sessionId = setup.body?.id ?? getCookieValue(setup.response.headers, "metabase.SESSION");
} else {
  const login = await jsonFetch("/api/session", {
    method: "POST",
    body: JSON.stringify({
      username: email,
      password,
    }),
  });

  must(login.response.ok, `login failed: ${login.response.status}`);
  sessionId = login.body?.id ?? getCookieValue(login.response.headers, "metabase.SESSION");
}

must(sessionId, "no Metabase session was returned");

const url = new URL(baseUrl);
const expires = Math.floor(Date.now() / 1000) + 86400;
const authState = {
  cookies: [
    {
      name: "metabase.SESSION",
      value: sessionId,
      domain: url.hostname,
      path: "/",
      expires,
      httpOnly: true,
      secure: url.protocol === "https:",
      sameSite: "Lax",
    },
  ],
  origins: [],
};

fs.writeFileSync(authStatePath, JSON.stringify(authState, null, 2));
