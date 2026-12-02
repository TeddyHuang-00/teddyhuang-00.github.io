import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import type { CollectionEntry } from "astro:content";
import { z } from "zod";

import postTemplate from "./post.typ?raw";
import siteTemplate from "./site.typ?raw";

const CACHE_DIR = ".cache/og-images";
// v1.2: colours are emitted as rgb (typst-ts 0.8 writes invalid hsl, rendered black)
const CACHE_VERSION = "v1.2";

const FontConfigSchema = z.looseObject({
  version: z.string().optional(),
  family_name: z.string().optional(),
});

/**
 * Get font version from cached config
 */
export const getFontVersion = (): string => {
  try {
    const configPath = join(process.cwd(), ".cache", "fonts", "config.json");
    const config = FontConfigSchema.parse(JSON.parse(readFileSync(configPath, "utf-8")));
    const family = config.family_name ?? "Maple Mono";
    const version = config.version ?? "unknown";
    return `${family} ${version}`;
  } catch (error) {
    throw new Error(`Failed to read font config`, {
      cause: error,
    });
  }
};

/**
 * Ensure cache directory exists (will be called lazily)
 */
const ensureCacheDir = () => {
  if (!existsSync(CACHE_DIR)) {
    mkdirSync(CACHE_DIR, { recursive: true });
  }
};

/**
 * Generate a stable hash for content-based cache invalidation
 */
const generateHash = (content: Record<string, unknown>): string => {
  const stringifiedContent = {} as Record<string, string | number>;
  for (const key of Object.keys(content)) {
    // Stringify nested objects and functions
    if (typeof content[key] === "object" && content[key] !== null) {
      stringifiedContent[key] = JSON.stringify(content[key]);
    } else if (typeof content[key] === "function") {
      // Convert functions to their string representation
      stringifiedContent[key] = content[key].toString();
    } else if (typeof content[key] === "number" || typeof content[key] === "string") {
      stringifiedContent[key] = content[key];
    }
  }
  const contentString = JSON.stringify(
    stringifiedContent,
    Object.keys(stringifiedContent).toSorted()
  );

  return createHash("sha256").update(contentString).digest("hex").slice(0, 16);
};

/**
 * Generate cache key for site OG image
 */
export const getSiteOgCacheKey = (useFont: boolean): string => {
  const siteData = {
    version: CACHE_VERSION,
    font: useFont ? getFontVersion() : undefined,
    // The following fields are commented out since they are not used in the current implementation, uncomment if they are included in the future
    // title: SITE.title,
    // author: SITE.author,
    // desc: SITE.desc,
  };
  const contentHash = generateHash(siteData);
  const functionHash = generateHash({ siteTemplate });
  return `site-${contentHash}-${functionHash}`;
};

/**
 * Generate cache key for post OG image
 */
export const getPostOgCacheKey = (post: CollectionEntry<"blog">, useFont: boolean): string => {
  const postData = {
    version: CACHE_VERSION,
    font: useFont ? getFontVersion() : undefined,
    title: post.data.title,
    author: post.data.author,
    locale: post.data.locale,
    // The following fields are commented out since they are not used in the current implementation, uncomment if they are included in the future
    // pubDatetime: post.data.pubDatetime?.toISOString(),
    // modDatetime: post.data.modDatetime?.toISOString(),
    // tags: post.data.tags,
  };
  const contentHash = generateHash(postData);
  const functionHash = generateHash({ postTemplate });
  return `post-${contentHash}-${functionHash}`;
};

/**
 * Get cached OG image if it exists
 *
 * Returns a standalone copy: for small files Node's `readFileSync` hands back a
 * view into a shared 64 KiB pool, and sending its `.buffer` would ship the
 * whole pool (a corrupt PNG) instead of the image.
 */
export const getCachedOgImage = (cacheKey: string): Uint8Array<ArrayBuffer> | null => {
  try {
    const cacheFilePath = join(CACHE_DIR, `${cacheKey}.png`);

    if (!existsSync(cacheFilePath)) {
      return null;
    }

    return new Uint8Array(readFileSync(cacheFilePath));
  } catch (error) {
    console.warn(`Failed to read cache: ${cacheKey}`, error);
    return null;
  }
};

/**
 * Cache OG image bytes with content-based key
 */
export const setCachedOgImage = (cacheKey: string, image: Uint8Array): void => {
  try {
    ensureCacheDir();
    const cacheFilePath = join(CACHE_DIR, `${cacheKey}.png`);
    writeFileSync(cacheFilePath, image);
    console.log(`Cached image: ${cacheKey}`);
  } catch (error) {
    console.error(`Failed to cache image: ${cacheKey}`, error);
  }
};

// Requests for the same image that arrive while it is being rendered share one job
const inFlight = new Map<string, Promise<Uint8Array<ArrayBuffer>>>();

/**
 * Wrapper function for cached OG image generation
 */
export const withOgImageCache = (
  cacheKey: string,
  generator: () => Promise<Uint8Array<ArrayBuffer>>
): Promise<Uint8Array<ArrayBuffer>> => {
  const cached = getCachedOgImage(cacheKey);
  if (cached) {
    return Promise.resolve(cached);
  }

  let job = inFlight.get(cacheKey);
  if (!job) {
    console.log(`Generating image: ${cacheKey}`);
    job = generator()
      .then((image) => {
        setCachedOgImage(cacheKey, image);
        return image;
      })
      .finally(() => {
        inFlight.delete(cacheKey);
      });
    inFlight.set(cacheKey, job);
  }
  return job;
};
