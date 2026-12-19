#!/usr/bin/env bash
# Build the certificate bundle (chain). Order matters:
#   server cert first, then intermediate(s), root optional.
# Usage: ./04-make-bundle.sh <server.crt> <intermediate_or_ca.crt> [more...] > fullchain.pem
set -euo pipefail
[ $# -ge 2 ] || { echo "usage: $0 server.crt intermediate.crt [...] > fullchain.pem" >&2; exit 1; }
for f in "$@"; do
  openssl x509 -in "$f" -noout 2>/dev/null || { echo "not a valid PEM cert: $f" >&2; exit 1; }
  openssl x509 -in "$f"      # re-emit as clean PEM, fixes stray whitespace/CRLF
done
