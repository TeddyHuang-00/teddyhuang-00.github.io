import { join } from "node:path";
import { Worker } from "node:worker_threads";

import type { CollectionEntry } from "astro:content";

import { getTranslations } from "@/i18n/utils";

import {
  getPostOgCacheKey,
  getSiteOgCacheKey,
  withOgImageCache,
} from "./og-templates/ogImageCache";
import postTemplate from "./og-templates/post.typ?raw";
import siteTemplate from "./og-templates/site.typ?raw";

const showText = false;
const fontPaths = showText ? [".cache/fonts"] : undefined;

// The worker is loaded by path rather than through Vite, so it resolves the
// same way in `astro dev` and during `astro build` (where this module is
// bundled into a chunk under dist/ and `import.meta.url` no longer points here).
const WORKER_PATH = join(process.cwd(), "src/utils/og-templates/og-worker.mjs");

type Png = Uint8Array<ArrayBuffer>;
type Pending = { resolve: (png: Png) => void; reject: (err: Error) => void };

let worker: Worker | undefined;
let nextId = 0;
const pending = new Map<number, Pending>();

const failAll = (err: Error) => {
  for (const { reject } of pending.values()) {
    reject(err);
  }
  pending.clear();
  worker = undefined;
};

const getWorker = (): Worker => {
  if (worker) {
    return worker;
  }
  const w = new Worker(WORKER_PATH);
  // Do not keep `astro build` alive once all pages are written
  w.unref();
  w.on("message", ({ id, png, error }: { id: number; png?: Png; error?: string }) => {
    const job = pending.get(id);
    if (!job) {
      return;
    }
    pending.delete(id);
    if (png) {
      job.resolve(png);
    } else {
      job.reject(new Error(error ?? "OG worker returned nothing"));
    }
  });
  w.on("error", (err: unknown) => {
    failAll(err instanceof Error ? err : new Error(String(err)));
  });
  w.on("exit", (code: number) => {
    failAll(new Error(`OG worker exited with code ${code}`));
  });
  worker = w;
  return w;
};

const render = (template: string, inputs?: Record<string, string>): Promise<Png> =>
  new Promise((resolve, reject) => {
    const id = nextId++;
    pending.set(id, { resolve, reject });
    // Node's worker postMessage takes no targetOrigin (that is the DOM API)
    // oxlint-disable-next-line unicorn/require-post-message-target-origin
    getWorker().postMessage({ id, template, inputs, fontPaths });
  });

export const generateOgImageForPost = (post: CollectionEntry<"blog">) => {
  const cacheKey = getPostOgCacheKey(post, showText);
  const localeString = getTranslations(post.data.locale);

  return withOgImageCache(cacheKey, () =>
    render(postTemplate, {
      title: post.data.title,
      author: post.data.author,
      site: localeString("site.title"),
      "show-text": String(showText),
    })
  );
};

export const generateOgImageForSite = () =>
  withOgImageCache(getSiteOgCacheKey(showText), () => render(siteTemplate));
