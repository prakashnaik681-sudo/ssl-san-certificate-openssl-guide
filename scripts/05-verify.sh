#!/usr/bin/env bash
# Verify a certificate: key match, chain, SAN, dates.
# Usage: ./05-verify.sh <server.crt> <server.key> <ca_or_chain.pem> [hostname]
set -euo pipefail
CRT="${1:?}"; KEY="${2:?}"; CHAIN="${3:?}"; HOST="${4:-}"
a=$(openssl x509 -in "$CRT" -noout -pubkey | openssl sha256)
b=$(openssl pkey -in "$KEY" -pubout | openssl sha256)
[ "$a" = "$b" ] && echo "OK  key matches certificate" || { echo "FAIL key does NOT match certificate"; exit 1; }
openssl verify -CAfile "$CHAIN" "$CRT"
openssl x509 -in "$CRT" -noout -subject -issuer -dates -ext subjectAltName
openssl x509 -in "$CRT" -noout -checkend $((30*86400)) && echo "OK  valid for more than 30 days" || echo "WARN expires within 30 days"
[ -n "$HOST" ] && openssl x509 -in "$CRT" -noout -checkhost "$HOST"
