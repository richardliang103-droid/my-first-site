#!/usr/bin/env node
// manifest-edit.mjs — add / remove deck entries in manifest.json
// usage:
//   node manifest-edit.mjs add '{"id":"...","title":"...","date":"YYYY-MM-DD","description":"...","path":"slides/.../index.html","theme":"..."}'
//   node manifest-edit.mjs remove <id>
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dir = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dir, "..");
const MF = path.join(ROOT, "manifest.json");

function localDate() {
  const d = new Date();
  const pad = (n) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}
const today = localDate();

function load() {
  try { return JSON.parse(fs.readFileSync(MF, "utf8")); }
  catch { return { title: "Slide Hub", subtitle: "我的簡報中心", updated: today, decks: [] }; }
}
function save(m) {
  m.updated = today;
  fs.writeFileSync(MF, JSON.stringify(m, null, 2) + "\n");
}

const [, , cmd, arg] = process.argv;
const m = load();
m.decks ||= [];

if (cmd === "add") {
  const d = JSON.parse(arg);
  if (!d.id) { console.error("error: deck needs an id"); process.exit(1); }
  m.decks = m.decks.filter((x) => x.id !== d.id); // upsert
  m.decks.push(d);
  m.decks.sort((a, b) => String(b.date || "").localeCompare(String(a.date || "")));
  save(m);
  console.log("✔ registered:", d.id);
} else if (cmd === "remove") {
  const before = m.decks.length;
  m.decks = m.decks.filter((x) => x.id !== arg);
  save(m);
  console.log(before === m.decks.length ? "⚠ not found in manifest: " + arg : "✔ removed from manifest: " + arg);
} else {
  console.error("usage: manifest-edit.mjs add '<json>' | remove <id>");
  process.exit(1);
}
