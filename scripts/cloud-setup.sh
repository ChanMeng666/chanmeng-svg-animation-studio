#!/usr/bin/env bash
# Prepare a fresh cloud session (Ubuntu 24.04, Node 22+). Safe to run again.
# `npm test` needs only `npm ci`; frame capture (verify:frames, verify:loop, doctor) needs a
# browser that playwright-core can start, and film-stills needs ffmpeg.
#
#   bash scripts/cloud-setup.sh        CLOUD_FFMPEG=0 skips ffmpeg
set -euo pipefail
cd "$(dirname "$0")/.."

npm ci
# --with-deps installs Chromium's system libraries through apt, which needs root.
npx playwright-core install --with-deps chromium || npx playwright-core install chromium

if [ "${CLOUD_FFMPEG:-1}" != 0 ] && ! command -v ffmpeg >/dev/null; then
  if [ "$(id -u)" = 0 ]; then apt-get update -qq && apt-get install -y -qq ffmpeg || true
  elif command -v sudo >/dev/null; then sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg || true
  fi
fi

node scripts/doctor.mjs || echo "doctor reported a problem: frame checks will report VERDICT: skipped."
