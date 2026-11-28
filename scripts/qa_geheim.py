#!/usr/bin/env python3
"""Verschlüsselung für den verdeckten Freigabe-Fotosatz (Messlatte 3.0, Punkt 2).

Das Repo ist öffentlich. Der Freigabesatz darf dort nur verschlüsselt liegen, damit niemand an ihm die
KI-Anweisungen verbessert. Zwei Schlüsselpaare (X25519, Verfahren: ECIES mit HKDF-SHA256 und AES-GCM):

* CI-Schlüssel: Der private Schlüssel entsteht in der CI aus einem vorhandenen Secret (OPENAI_API_KEY,
  übergeben als QA_FREIGABE_SEED) und verlässt die CI nie. Mit dem öffentlichen Teil (qa/testfotos/freigabe.ci.pub)
  wird der Freigabesatz verschlüsselt (qa/testfotos/freigabe.enc). Wird das Secret erneuert, ändert sich der
  Schlüssel: dann `ci-pub` neu ausgeben lassen und den Satz neu verschlüsseln.
* Leser-Schlüssel: Der Test-Strang und der Prüfer haben den privaten Teil (Projektordner, nicht im Repo).
  Die CI verschlüsselt die Einzelbefunde des Freigabelaufs damit (docs/qualitaet/freigabe/*.enc).

Aufrufe:
  qa_geheim.py keygen <privat-datei>            neues Leser-Schlüsselpaar, druckt den öffentlichen Teil
  qa_geheim.py ci-pub                           öffentlicher CI-Schlüssel (braucht QA_FREIGABE_SEED)
  qa_geheim.py encrypt <pub-datei> <ein> <aus>
  qa_geheim.py decrypt-ci <ein> <aus>           (braucht QA_FREIGABE_SEED)
  qa_geheim.py decrypt <privat-datei> <ein> <aus>
"""
import base64
import hashlib
import os
import sys
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey, X25519PublicKey
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

MAGIC = b"QAF1"
RAW = dict(encoding=serialization.Encoding.Raw, format=serialization.PublicFormat.Raw)


def _pub_bytes(key):
    return key.public_key().public_bytes(**RAW)


def ci_private():
    seed = os.environ.get("QA_FREIGABE_SEED", "")
    if not seed:
        sys.exit("QA_FREIGABE_SEED fehlt")
    return X25519PrivateKey.from_private_bytes(hashlib.sha256(b"foto-ki-qa-freigabe-v1:" + seed.encode()).digest())


def load_private(path):
    return X25519PrivateKey.from_private_bytes(base64.b64decode(Path(path).read_text().strip()))


def _key(shared, eph_pub, rcpt_pub):
    return HKDF(algorithm=hashes.SHA256(), length=32, salt=eph_pub + rcpt_pub, info=b"qa-freigabe").derive(shared)


def encrypt(pub_b64, data):
    rcpt = X25519PublicKey.from_public_bytes(base64.b64decode(pub_b64.strip()))
    eph = X25519PrivateKey.generate()
    eph_pub = _pub_bytes(eph)
    key = _key(eph.exchange(rcpt), eph_pub, rcpt.public_bytes(**RAW))
    nonce = os.urandom(12)
    return MAGIC + eph_pub + nonce + AESGCM(key).encrypt(nonce, data, None)


def decrypt(private, blob):
    if blob[:4] != MAGIC:
        raise ValueError("kein Freigabe-Geheimnis")
    eph_pub, nonce, body = blob[4:36], blob[36:48], blob[48:]
    key = _key(private.exchange(X25519PublicKey.from_public_bytes(eph_pub)), eph_pub, _pub_bytes(private))
    return AESGCM(key).decrypt(nonce, body, None)


def main():
    cmd, *a = sys.argv[1:] or ["-h"]
    if cmd == "keygen":
        k = X25519PrivateKey.generate()
        raw = k.private_bytes(serialization.Encoding.Raw, serialization.PrivateFormat.Raw, serialization.NoEncryption())
        Path(a[0]).write_text(base64.b64encode(raw).decode() + "\n")
        print(base64.b64encode(_pub_bytes(k)).decode())
    elif cmd == "ci-pub":
        print(base64.b64encode(_pub_bytes(ci_private())).decode())
    elif cmd == "encrypt":
        Path(a[2]).write_bytes(encrypt(Path(a[0]).read_text(), Path(a[1]).read_bytes()))
    elif cmd == "decrypt-ci":
        Path(a[1]).write_bytes(decrypt(ci_private(), Path(a[0]).read_bytes()))
    elif cmd == "decrypt":
        Path(a[2]).write_bytes(decrypt(load_private(a[0]), Path(a[1]).read_bytes()))
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
