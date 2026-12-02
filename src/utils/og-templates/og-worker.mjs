// Renders OG images off the main thread.
//
// Typst compilation in typst-ts is synchronous and takes a few hundred
// milliseconds per image (more on the first call, which also loads packages).
// Run on the main thread it stalls the dev server: the astro-og toolbar app
// fetches the og:image of every page you open, so each navigation would freeze
// every other request until the image is done. This worker keeps one compiler
// alive and answers `{ id, template, inputs, fontPaths }` messages with
// `{ id, png }` or `{ id, error }`.
//
// Plain .mjs on purpose: it is loaded by path with `new Worker()`, outside
// Vite's module graph, so it must not need any transform.
import { parentPort } from "node:worker_threads";

import { NodeCompiler } from "@myriaddreamin/typst-ts-node-compiler";
import sharp from "sharp";

/**
 * @typedef {{ plainSvg(opts: { mainFileContent: string; inputs?: Record<string, string> }): string }} Compiler
 * @typedef {{ id: number; template: string; inputs?: Record<string, string>; fontPaths?: string[] }} Job
 */

/** @type {Map<string, Compiler>} */
const compilers = new Map();

/**
 * @param {string[] | undefined} fontPaths
 * @returns {Compiler}
 */
const getCompiler = (fontPaths) => {
  const key = JSON.stringify(fontPaths ?? null);
  let compiler = compilers.get(key);
  if (!compiler) {
    /** @type {Compiler} */
    const created = NodeCompiler.create({
      workspace: ".",
      fontArgs: fontPaths ? [{ fontPaths }] : undefined,
    });
    compiler = created;
    compilers.set(key, compiler);
  }
  return compiler;
};

/**
 * @param {Job} job
 * @returns {Promise<Uint8Array<ArrayBuffer>>}
 */
const renderPng = async ({ template, inputs, fontPaths }) => {
  /** @type {string} */
  let svg;
  try {
    svg = getCompiler(fontPaths).plainSvg({ mainFileContent: template, inputs });
  } catch (err) {
    // typst-ts puts the diagnostics on `err.code` and leaves `message` empty
    /** @type {unknown} */
    const code = typeof err === "object" && err !== null && "code" in err ? err.code : undefined;
    throw new Error(
      `OG template failed to compile\n${typeof code === "string" ? code : String(err)}`,
      { cause: err }
    );
  }
  const png = await sharp(Buffer.from(svg), { density: 72 })
    .png({ compressionLevel: 9, effort: 10 })
    .toBuffer();
  // Copy into a standalone ArrayBuffer so it can be transferred
  return new Uint8Array(png);
};

const port = parentPort;
if (!port) {
  throw new Error("og-worker.mjs must run as a worker thread");
}

/** @param {unknown} err */
const reportError = (err) => (err instanceof Error ? err.message : String(err));

/** @param {Job} job */
const onJob = (job) => {
  renderPng(job).then(
    (png) => {
      port.postMessage({ id: job.id, png }, [png.buffer]);
    },
    (err) => {
      port.postMessage({ id: job.id, error: reportError(err) });
    }
  );
};

port.on("message", onJob);
