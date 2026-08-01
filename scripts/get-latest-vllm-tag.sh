#!/usr/bin/env bash
#
# get-latest-vllm-tag.sh — resolve the current image tag for
# ghcr.io/tenstorrent/tt-inference-server/vllm-tt-metal-src-release-ubuntu-22.04-amd64
#
# Tenstorrent doesn't publish a "latest" tag for that image, and the GitHub
# release's .tag_name (e.g. "v0.13.0") is not the same string as the image
# tag. Instead, the actual image tag is only mentioned in the release body
# text, so we scrape it from there.
#
# Set GITHUB_TOKEN to avoid GitHub API rate limiting in CI; not required.

set -euo pipefail

RELEASE_URL="https://api.github.com/repos/tenstorrent/tt-inference-server/releases/latest"
IMAGE_PREFIX="vllm-tt-metal-src-release-ubuntu-22.04-amd64:"

curl_args=(-sS -H "Accept: application/vnd.github+json")
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  curl_args+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

release_json="$(curl "${curl_args[@]}" "$RELEASE_URL")" || {
  echo "get-latest-vllm-tag: failed to fetch $RELEASE_URL" >&2
  exit 1
}

release_body="$(echo "$release_json" | jq -r '.body // empty')"
if [[ -z "$release_body" ]]; then
  echo "get-latest-vllm-tag: could not read release body from $RELEASE_URL" >&2
  exit 1
fi

tag="$(echo "$release_body" | grep -oE "${IMAGE_PREFIX}[A-Za-z0-9._-]+" | head -n1 | sed "s/^${IMAGE_PREFIX}//")"

if [[ -z "$tag" ]]; then
  echo "get-latest-vllm-tag: no tag matching '${IMAGE_PREFIX}[A-Za-z0-9._-]+' found in latest release body" >&2
  exit 1
fi

echo "$tag"
