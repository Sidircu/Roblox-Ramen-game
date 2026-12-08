// Renders the game icon and the thumbnails of the Roblox page (drawn in tools/marketing/art.html)
// to PNG files in assets/marketing, at the sizes Roblox asks for (icon 512x512, thumbnails 1920x1080).
//
//   node tools/marketing/render.js              every picture, in English and Italian
//   node tools/marketing/render.js cook it      one scene in one language
//
// With a Studio screenshot saved as assets/marketing/screens/title.png it also makes
// thumb1_title_shot.png: the same title over the real game.
// The title font (Fredoka One, SIL Open Font License) is fetched once with npm into build/fonts.
// Needs Node with Playwright and its Chromium.
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execSync } = require("child_process");
const { chromium } = require("playwright");

const ROOT = path.resolve(__dirname, "..", "..");
const OUT = path.join(ROOT, "assets", "marketing");
const FONT = path.join(ROOT, "build", "fonts", "FredokaOne.woff2");
const PAGE = "file://" + path.join(__dirname, "art.html");

const JOBS = [
  { scene: "icon", file: "icon.png", w: 512, h: 512 },
  { scene: "title", file: "thumb1_title.png", w: 1920, h: 1080 },
  { scene: "cook", lang: "en", file: "thumb2_cook_en.png", w: 1920, h: 1080 },
  { scene: "cook", lang: "it", file: "thumb2_cook_it.png", w: 1920, h: 1080 },
  { scene: "decorate", lang: "en", file: "thumb3_decorate_en.png", w: 1920, h: 1080 },
  { scene: "decorate", lang: "it", file: "thumb3_decorate_it.png", w: 1920, h: 1080 },
];

function ensureFont() {
  if (fs.existsSync(FONT)) return true;
  try {
    fs.mkdirSync(path.dirname(FONT), { recursive: true });
    const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "fredoka-"));
    execSync("npm pack @fontsource/fredoka-one@5.0.0 --silent", { cwd: tmp, stdio: "pipe" });
    const tgz = fs.readdirSync(tmp).find((f) => f.endsWith(".tgz"));
    execSync(`tar -xzf "${tgz}"`, { cwd: tmp, stdio: "pipe" });
    fs.copyFileSync(path.join(tmp, "package", "files", "fredoka-one-latin-400-normal.woff2"), FONT);
    return true;
  } catch (e) {
    console.warn("could not fetch the title font (a bold system font stands in): " + e.message);
    return false;
  }
}

async function main() {
  const [onlyScene, onlyLang] = process.argv.slice(2);
  ensureFont();
  fs.mkdirSync(OUT, { recursive: true });
  const jobs = JOBS.filter((j) => (!onlyScene || j.scene === onlyScene) && (!onlyLang || !j.lang || j.lang === onlyLang));
  const shot = path.join(OUT, "screens", "title.png");
  if (fs.existsSync(shot) && (!onlyScene || onlyScene === "title")) {
    jobs.push({ scene: "title", file: "thumb1_title_shot.png", w: 1920, h: 1080, shot: "file://" + shot });
  }
  const browser = await chromium.launch();
  for (const j of jobs) {
    const page = await browser.newPage({ viewport: { width: j.w, height: j.h }, deviceScaleFactor: 1 });
    const q = new URLSearchParams({ scene: j.scene, lang: j.lang || "en" });
    if (j.shot) q.set("shot", j.shot);
    await page.goto(PAGE + "?" + q.toString());
    await page.waitForFunction(() => window.__ready === true, null, { timeout: 30000 });
    const file = path.join(OUT, j.file);
    await page.locator("svg").first().screenshot({ path: file });
    console.log("wrote " + path.relative(ROOT, file));
    await page.close();
  }
  await browser.close();
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
