# SSL/TLS Certificates with OpenSSL: CSR, SAN, Own CA, Bundle, Install

A practical, step-by-step toolkit for the everyday certificate jobs:

- create a private key and a **CSR** (certificate signing request)
- add **SAN** (Subject Alternative Name) entries so one certificate covers several names
- get the certificate signed by a public CA, or by **your own internal CA**
- build the **certificate bundle (chain)** in the right order
- install it on **Nginx** and **Apache**
- verify key/certificate match, chain, SAN and expiry

Author: R Prakash Naik (network and infrastructure engineer, Linux / firewalls / VMware).

## Layout

| Path | Purpose |
|---|---|
| `config/san.cnf` | CSR template with SAN list (edit names first) |
| `config/ca.cnf`, `config/server_ext.cnf` | Settings for the internal CA and for signed server certificates |
| `scripts/01-create-ca.sh` | Create a private root CA |
| `scripts/02-create-san-csr.sh` | Create key + CSR with SANs |
| `scripts/03-sign-csr-with-ca.sh` | Sign a CSR with your CA |
| `scripts/04-make-bundle.sh` | Build the chain file in the correct order |
| `scripts/05-verify.sh` | Check key match, chain, SAN, expiry, hostname |
| `examples/nginx.conf`, `examples/apache.conf` | Install snippets |

## Quick start (internal CA)

```bash
# 1. Create your own CA (asks for a passphrase; keep ca/ca.key safe and offline)
./scripts/01-create-ca.sh ./ca

# 2. Edit config/san.cnf (CN and DNS.x names), then create key + CSR
./scripts/02-create-san-csr.sh config/san.cnf ./server

# 3. Sign the CSR with your CA
./scripts/03-sign-csr-with-ca.sh server/server.csr ca server/server.crt

# 4. Build the bundle: server certificate first, then CA/intermediates
./scripts/04-make-bundle.sh server/server.crt ca/ca.crt > server/fullchain.pem

# 5. Verify
./scripts/05-verify.sh server/server.crt server/server.key ca/ca.crt www.example.com
```

For unattended runs only (testing), set `CA_PASS` in the environment to skip the passphrase prompt.

## Using a public CA instead

1. Run step 2 to create `server.key` and `server.csr`. Check that the SAN list is correct.
2. Paste the **CSR** (never the key) into the CA's portal and complete domain validation.
3. Download the issued certificate and the CA's intermediate certificate(s).
4. Build the bundle (step 4): `./scripts/04-make-bundle.sh issued.crt intermediate.crt > fullchain.pem`
5. Verify with step 5 and install (below).

## Install

Copy files to the server (private key readable by root only):

```bash
sudo install -d -m 755 /etc/ssl/example
sudo install -m 644 fullchain.pem /etc/ssl/example/fullchain.pem
sudo install -m 600 server.key     /etc/ssl/example/server.key
```

Then use `examples/nginx.conf` or `examples/apache.conf`, test the config, and reload.

## Handy checks

```bash
# What does the server actually present?
openssl s_client -connect www.example.com:443 -servername www.example.com -showcerts </dev/null

# Expiry date of a remote site
echo | openssl s_client -connect www.example.com:443 -servername www.example.com 2>/dev/null | openssl x509 -noout -dates

# Does the key match the certificate? (the two hashes must be identical)
openssl x509 -in server.crt -noout -pubkey | openssl sha256
openssl pkey -in server.key -pubout        | openssl sha256

# Does the CSR contain the SANs you expect?
openssl req -in server.csr -noout -text | grep -A1 "Alternative Name"

# Convert PEM to PFX/PKCS#12 (for Windows/IIS or some appliances)
openssl pkcs12 -export -inkey server.key -in server.crt -certfile ca.crt -out server.pfx
```

## Common problems

- **Browser says "incomplete chain" or "unable to get local issuer":** the bundle is missing the intermediate certificate, or is in the wrong order (server certificate must be first).
- **Name mismatch:** the hostname is not in the SAN list. Modern browsers ignore the CN, so every name must be a SAN.
- **Nginx fails to start after install:** the key does not match the certificate. Run the key-match check above.
- **Clients do not trust an internal CA certificate:** import `ca.crt` into the client or OS trust store.

## Security notes

- Never commit or send private keys (`.gitignore` blocks them here).
- Protect the CA key with a passphrase and keep it off servers.
- Keep server certificate lifetimes short (the scripts default to 397 days).

## Testing status

The OpenSSL scripts (CA creation, SAN CSR, signing, bundle, verification) were run end to end with OpenSSL 3.0.13 on Linux. The Nginx and Apache snippets are standard configurations, so test them on your own server (`nginx -t` / `apachectl configtest`) before production use.
