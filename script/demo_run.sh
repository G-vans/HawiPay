#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -n "${HAWIPAY_DEMO_VERBOSE:-}" ]]; then
  set -x
fi

bin/rails hawipay:demo:seed
bin/rails hawipay:demo:metrics
