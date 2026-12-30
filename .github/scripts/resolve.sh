#!/usr/bin/env bash
set -euo pipefail

ref=${BASE_REF:-php:$PHP_TAG}
# One input must never expand into a second BuildKit argument or step output.
[[ $ref =~ ^[a-zA-Z0-9_][a-zA-Z0-9._:/-]*(@sha256:[a-f0-9]{64})?$ ]] ||
  { echo "Invalid base image reference" >&2; exit 1; }
[[ $IMAGICK_VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+[a-zA-Z0-9.]*$ ]] ||
  { echo "Expected an Imagick release version" >&2; exit 1; }

name=${ref%@*}
last=${name##*/}
tag=latest
if [[ $last == *:* ]]; then tag=${last##*:}; fi
manifest=$(mktemp)
trap 'rm -f "$manifest"' EXIT
docker buildx imagetools inspect --raw "$ref" > "$manifest"
if jq -e '.manifests' "$manifest" >/dev/null; then
  digest=$(jq -er '
    [.manifests[] | select(.platform.os == "linux" and .platform.architecture == "amd64") | .digest]
    | if length == 1 then .[0] else error("Expected one linux/amd64 base") end
  ' "$manifest")
else
  digest="sha256:$(sha256sum "$manifest" | cut -d" " -f1)"
fi
[[ $digest =~ ^sha256:[0-9a-f]{64}$ ]]
echo "Selected $name@$digest for linux/amd64"
printf 'pinned=%s@%s\ndigest=%s\ntag=%s\nattempt=%s\n' \
  "$name" "$digest" "$digest" "$tag" "$GITHUB_RUN_ATTEMPT" >> "$GITHUB_OUTPUT"
