CACHE_DIR := ".cache"
OG_CACHE_DIR := CACHE_DIR / "og-images"
FONT_VERSION := "7.9"
FONT_CACHE_DIR := CACHE_DIR / "fonts"
FONT_CACHE_FILE := FONT_CACHE_DIR / "MapleMono-v" + FONT_VERSION + ".zip"
FONT_CACHE_EXISTS := path_exists(FONT_CACHE_FILE)

@font:
    mkdir -p {{ FONT_CACHE_DIR }}
    {{ FONT_CACHE_EXISTS }} || \
        (wget https://github.com/subframe7536/maple-font/releases/download/v{{ FONT_VERSION }}/MapleMono-NF-CN-unhinted.zip -O {{ FONT_CACHE_FILE }} && \
        unzip -o {{ FONT_CACHE_FILE }} -d {{ FONT_CACHE_DIR }})

@font-version:
    echo "font-version={{ FONT_VERSION }}"

@install:
    bun install --frozen-lockfile

format: install
    typstyle --check ./src
    bun run format
    bun rustywind --check-formatted ./content ./src
    bun rustywind --check-formatted --custom-regex "@apply ([_a-zA\.-Z0-9\s\-:\[\]]+?);" ./src

check: install
    bun astro check
    bun run lint

fix-all:
    typstyle --inplace ./src
    bun rustywind --write ./content ./src
    bun rustywind --write --custom-regex "@apply ([_a-zA\.-Z0-9\s\-:\[\]]+?);" ./src
    bun run format:fix
    bun run lint:fix

dev: install font
    bun astro dev

build: install check font
    bun astro build
    cp -r dist/pagefind public/

clean-build: clean && build

preview: install
    bun astro preview

sync: install
    bun astro sync

clean:
    rm -rf dist public/pagefind public/assets/generated node_modules .astro

cache-clean-og:
    rm -rf {{ OG_CACHE_DIR }}

cache-clean-font:
    rm -rf {{ FONT_CACHE_DIR }}
