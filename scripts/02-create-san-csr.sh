#!/usr/bin/env bash
# Create a private key and a CSR with Subject Alternative Names.
# Usage: ./02-create-san-csr.sh [san.cnf] [output_dir]
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
CNF="${1:-$HERE/config/san.cnf}"; OUT="${2:-./server}"
mkdir -p "$OUT"; chmod 700 "$OUT"
[ -e "$OUT/server.key" ] && { echo "$OUT/server.key exists - refusing to overwrite"; exit 1; }
openssl req -new -newkey rsa:2048 -nodes -keyout "$OUT/server.key" \
  -out "$OUT/server.csr" -config "$CNF"
chmod 600 "$OUT/server.key"
echo "--- CSR contents (check the SAN list) ---"
openssl req -in "$OUT/server.csr" -noout -text | grep -A1 -E "Subject:|Alternative Name"
echo "Send $OUT/server.csr to your CA (public CA portal or your own CA). NEVER send server.key."
