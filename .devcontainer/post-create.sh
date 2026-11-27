#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 The mop contributors
# SPDX-License-Identifier: MIT
set -euo pipefail
sudo apt-get update -q
sudo apt-get install -y -q --no-install-recommends shellcheck
npm ci --no-fund
git submodule update --init --recursive ||
  echo "warn: some variants could not be fetched; check credentials, then run scripts/mop sync"
scripts/mop doctor || true
