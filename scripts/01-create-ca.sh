#!/usr/bin/env bash
# Create a private root CA (key + self-signed certificate).
# Usage: ./01-create-ca.sh [output_dir] [days]
set -euo pipefail
OUT="${1:-./ca}"; DAYS="${2:-3650}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$OUT"; chmod 700 "$OUT"
[ -e "$OUT/ca.key" ] && { echo "CA already exists in $OUT - refusing to overwrite"; exit 1; }
# Passphrase: prompted, or set CA_PASS in the environment for unattended/test runs.
PO=(); PI=()
[ -n "${CA_PASS:-}" ] && { PO=(-passout env:CA_PASS); PI=(-passin env:CA_PASS); }
openssl genrsa -aes256 "${PO[@]}" -out "$OUT/ca.key" 4096
chmod 600 "$OUT/ca.key"
openssl req -x509 -new "${PI[@]}" -key "$OUT/ca.key" -sha256 -days "$DAYS" \
  -config "$HERE/config/ca.cnf" -out "$OUT/ca.crt"
echo "CA created: $OUT/ca.crt (give this file to clients that must trust it)"
openssl x509 -in "$OUT/ca.crt" -noout -subject -dates
