#!/usr/bin/env bash
set -euo pipefail

# Run from the repository root, wherever the script is called from
cd "$(dirname "$(readlink -f "$0")")/.."

REPO="${REPO:-anefzaoui/misterdownloadmanager}"
NIX_FILE="${NIX_FILE:-home-manager/misterdownloadmanager.nix}"
ENV_OUT="${ENV_OUT:-${GITHUB_ENV:-/dev/null}}"
TARGET_TAG="${TARGET_TAG:-}"
ASSET_REGEX="${ASSET_REGEX:-linux-x86_64\.AppImage$}"

for cmd in curl jq nix sed; do
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Missing dependency: $cmd"
		exit 1
	fi
done

if [ ! -f "$NIX_FILE" ]; then
	echo "Nix file not found: $NIX_FILE"
	exit 1
fi

CURRENT_URL=$(sed -nE 's/^[[:space:]]*url = "([^"]*)";/\1/p' "$NIX_FILE")
CURRENT_HASH=$(sed -nE 's/^[[:space:]]*hash = "([^"]*)";/\1/p' "$NIX_FILE")

echo "Current URL:  $CURRENT_URL"
echo "Current Hash: $CURRENT_HASH"

AUTH_ARGS=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
	AUTH_ARGS=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

if [ -n "$TARGET_TAG" ]; then
	API_URL="https://api.github.com/repos/${REPO}/releases/tags/${TARGET_TAG}"
else
	API_URL="https://api.github.com/repos/${REPO}/releases/latest"
fi

RELEASE_JSON=$(
	curl -fsSL \
		--retry 3 \
		--retry-delay 2 \
		-H "Accept: application/vnd.github+json" \
		"${AUTH_ARGS[@]}" \
		"$API_URL"
)

TAG_NAME=$(jq -r '.tag_name // empty' <<<"$RELEASE_JSON")

ASSET_NAME=$(
	jq -er --arg re "$ASSET_REGEX" '
    [.assets[] | select(.name | test($re; "i")) | .name][0] // empty
  ' <<<"$RELEASE_JSON"
) || {
	echo "No matching asset found for regex '$ASSET_REGEX'."
	jq -r '.assets[].name' <<<"$RELEASE_JSON" || true
	echo "UPDATE_DETECTED=false" >>"$ENV_OUT"
	exit 1
}

DOWNLOAD_URL=$(
	jq -er --arg name "$ASSET_NAME" '
    [.assets[] | select(.name == $name) | .browser_download_url][0] // empty
  ' <<<"$RELEASE_JSON"
)

DIGEST=$(
	jq -r --arg name "$ASSET_NAME" '
    [.assets[] | select(.name == $name) | .digest // empty][0] // empty
  ' <<<"$RELEASE_JSON"
)

LATEST_VERSION="${TAG_NAME#v}"
if [ -z "$LATEST_VERSION" ]; then
	LATEST_VERSION=$(sed -E 's/^[^0-9]*([0-9]+\.[0-9]+\.[0-9]+).*$/\1/' <<<"$ASSET_NAME")
fi

NEW_HASH=""
if [[ "$DIGEST" == sha256:* ]]; then
	NEW_HASH=$(nix hash convert --hash-algo sha256 --from base16 "${DIGEST#sha256:}") || NEW_HASH=""
fi

# Without a digest, an unchanged URL is taken as unchanged (avoids downloading on every run)
if [ -z "$NEW_HASH" ] && [ "$CURRENT_URL" = "$DOWNLOAD_URL" ]; then
	NEW_HASH="$CURRENT_HASH"
fi

if [ -z "$NEW_HASH" ]; then
	TEMP_FILE=$(mktemp)
	trap 'rm -f "$TEMP_FILE"' EXIT

	curl -fL --retry 3 --retry-delay 2 "$DOWNLOAD_URL" -o "$TEMP_FILE"
	[ -s "$TEMP_FILE" ] || {
		echo "Downloaded file is empty."
		exit 1
	}
	NEW_HASH=$(nix hash file --type sha256 "$TEMP_FILE")
fi

if [[ "$NEW_HASH" != sha256-* ]]; then
	echo "Failed to calculate SRI hash (got: '${NEW_HASH}')."
	exit 1
fi

# Compare the hash too: an asset can be re-uploaded under the same URL
if [ "$CURRENT_URL" = "$DOWNLOAD_URL" ] && [ "$CURRENT_HASH" = "$NEW_HASH" ]; then
	echo "Mister Download Manager is already up-to-date."
	echo "UPDATE_DETECTED=false" >>"$ENV_OUT"
	exit 0
fi

sed -i -E \
	"s|^[[:space:]]*version = \"[^\"]*\";|  version = \"${LATEST_VERSION}\";|" \
	"$NIX_FILE"

sed -i -E \
	"s|^[[:space:]]*url = \"[^\"]*\";|  url = \"${DOWNLOAD_URL}\";|" \
	"$NIX_FILE"

sed -i -E \
	"s|^[[:space:]]*hash = \"[^\"]*\";|  hash = \"${NEW_HASH}\";|" \
	"$NIX_FILE"

{
	echo "UPDATE_DETECTED=true"
	echo "LATEST_VERSION=$LATEST_VERSION"
} >>"$ENV_OUT"

echo "Updated $NIX_FILE -> $LATEST_VERSION ($ASSET_NAME)"
