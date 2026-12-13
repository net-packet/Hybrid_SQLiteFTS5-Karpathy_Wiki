#!/usr/bin/env bash
# Fails if a published template file still reaches doclib.py through an absolute path.
# The search pattern lives here, not in template/, because a grep pattern written into
# the file it scans matches itself and hides the real hits.
set -u
cd "$(dirname "$0")/.." || exit 2
bad=$(grep -rn "python3 /opt/data/documents/\|cd /opt/data/documents" template/ || true)
if [ -z "$bad" ]; then
  echo "portable: 0 absolute command paths"
  exit 0
fi
echo "$bad"
echo "portable: FAIL — regenerate those files from the live copy"
exit 1
