#!/bin/bash
# Kennwort der privaten Seite: aus einem GitHub-Geheimnis abgeleitet, nie im Repo und nie im Protokoll.
printf 'test-apps-seite-1' | openssl dgst -sha256 -hmac "$CLOUDFLARE_API_TOKEN" -r | cut -c1-40
