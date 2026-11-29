#!/usr/bin/env bash
#
# Build the wordpress.org-ready ZIP for the CaptchaLa WP plugin.
#
#   1. Stage the runtime files into a temp dir (dev files excluded).
#   2. composer install --no-dev --optimize-autoloader inside the stage, so
#      the shipped vendor/ always matches composer.json and never picks up
#      a stale local vendor/.
#   3. Zip into release/wordpress-<version>.zip as `captchala/`.
#
# Usage:
#   ./build.sh                      # SDK from Packagist (release builds)
#   VERSION=1.0.1 ./build.sh
#   CAPTCHALA_SDK_PATH=/path/to/captchala-php ./build.sh
#       Pre-release build against a local checkout of the PHP SDK (composer
#       path repository). Not for publishing: composer records the local
#       path in vendor/composer/installed.json.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

command -v composer >/dev/null 2>&1 || { echo "[captchala-wp] composer is required" >&2; exit 1; }

VERSION="${VERSION:-$(grep -oE "Version:[[:space:]]+[0-9]+\.[0-9]+\.[0-9]+" captchala.php | awk '{print $2}')}"
rm -rf release
mkdir -p release
STAGE="$(mktemp -d)"
trap 'rm -rf "${STAGE}"' EXIT
mkdir -p "${STAGE}/captchala"

# wordpress.org's plugin scanner rejects unknown files in the root, and we
# don't want to leak dev tooling into the public download. Keep only what
# the plugin needs at runtime. assets/ holds the admin CSS/JS (shipped);
# the banner/icon/screenshot PNGs belong to the wordpress.org SVN assets
# folder, not the plugin ZIP.
#
# composer.json is intentionally KEPT: the plugin ships a populated vendor/
# directory and the wp.org checker flags `vendor without composer.json`.
tar \
    --exclude='./release' \
    --exclude='./vendor' \
    --exclude='./composer.lock' \
    --exclude='./.git' \
    --exclude='./.gitignore' \
    --exclude='./tests' \
    --exclude='./node_modules' \
    --exclude='./*.zip' \
    --exclude='./build.sh' \
    --exclude='./SUBMIT.md' \
    --exclude='./INTEGRATIONS.md' \
    --exclude='./assets/banner-*' \
    --exclude='./assets/icon-*' \
    --exclude='./assets/screenshot-*' \
    -cf - . | ( cd "${STAGE}/captchala" && tar -xf - )

(
    cd "${STAGE}/captchala"
    if [[ -n "${CAPTCHALA_SDK_PATH:-}" ]]; then
        cp composer.json composer.json.orig
        composer config repositories.captchala-sdk \
            "{\"type\":\"path\",\"url\":\"${CAPTCHALA_SDK_PATH}\",\"options\":{\"symlink\":false,\"versions\":{\"captchala/captchala-php\":\"1.2.9\"}}}"
        composer update --no-dev --optimize-autoloader --no-interaction --no-progress
        mv composer.json.orig composer.json
        # The lock file would point at the local path; drop it.
        rm -f composer.lock
    elif [[ -f "${SCRIPT_DIR}/composer.lock" ]]; then
        cp "${SCRIPT_DIR}/composer.lock" .
        composer install --no-dev --optimize-autoloader --no-interaction --no-progress
    else
        composer update --no-dev --optimize-autoloader --no-interaction --no-progress
    fi
)

# Require captchala/captchala-php 1.2.8 or newer in the bundled vendor/.
SDK_VERSION="$(php -r '$i = require $argv[1]; echo ltrim($i["versions"]["captchala/captchala-php"]["pretty_version"] ?? "", "v");' "${STAGE}/captchala/vendor/composer/installed.php")"
if ! php -r 'exit(version_compare($argv[1], "1.2.8", ">=") ? 0 : 1);' "$SDK_VERSION"; then
    echo "[captchala-wp] bundled captchala-php (${SDK_VERSION:-unknown}) is older than 1.2.8; aborting" >&2
    exit 1
fi

# Bundled libraries ship their own test suites / dev config; drop them.
find "${STAGE}/captchala/vendor" -mindepth 3 -maxdepth 3 \
    \( -name tests -o -name phpunit.xml -o -name phpunit.xml.dist -o -name composer.lock \) \
    -exec rm -rf {} +
rm -f "${STAGE}"/captchala/vendor/captchala/captchala-php/CHANGELOG*.md

# wp.org plugin checker bans hidden files anywhere in the plugin tree
# (.gitignore, .editorconfig, .github/, .DS_Store, ...). Strip them from
# every level, including ones that came in via vendor/.
find "${STAGE}/captchala" -name '.*' -not -name '.' -not -name '..' -prune -exec rm -rf {} +

( cd "${STAGE}" && zip -rq "${SCRIPT_DIR}/release/wordpress-${VERSION}.zip" captchala )
echo "[captchala-wp] Built release/wordpress-${VERSION}.zip"
