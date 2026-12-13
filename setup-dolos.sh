#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
if [ "$(id -u)" -eq 0 ]; then
    echo "Run setup as your normal user." >&2
    exit 1
fi
python3 -m venv .venv
.venv/bin/python -m pip --isolated install --disable-pip-version-check --no-index --find-links "$PWD/python/wheels" -r python/requirements.txt python/dolos*.whl
.venv/bin/python -m pip check
