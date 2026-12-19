#!/usr/bin/env bash
# Sign a CSR with your own CA (internal certificates).
# Usage: ./03-sign-csr-with-ca.sh <csr> <ca_dir> <out_cert> [days]
set -euo pipefail
CSR="${1:?csr file}"; CA="${2:?ca dir}"; OUT="${3:?output cert}"; DAYS="${4:-397}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
PI=(); [ -n "${CA_PASS:-}" ] && PI=(-passin env:CA_PASS)   # or you will be prompted
openssl x509 -req "${PI[@]}" -in "$CSR" -CA "$CA/ca.crt" -CAkey "$CA/ca.key" \
  -CAcreateserial -out "$OUT" -days "$DAYS" -sha256 \
  -extfile "$HERE/config/server_ext.cnf" -copy_extensions copy
echo "Signed: $OUT"
openssl x509 -in "$OUT" -noout -subject -issuer -dates -ext subjectAltName
