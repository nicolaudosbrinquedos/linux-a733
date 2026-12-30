#!/usr/bin/python3 -I
# Crypto engine test: every algorithm of sun8i-ce against hashlib/openssl, through AF_ALG.
# SPDX-License-Identifier: GPL-2.0
import hashlib, os, socket, subprocess, sys
S = "-sun8i-ce"; bad = 0
def say(ok, n, x=""):
    global bad; bad |= not ok; print("OK" if ok else "FALHOU", n, x, flush=True)
for h in ("md5", "sha1", "sha224", "sha256", "sha384", "sha512"):
    try:
        for n in (64, 4096, 65536, 1000003):
            d = os.urandom(n)
            with socket.socket(socket.AF_ALG, socket.SOCK_SEQPACKET) as a:
                a.bind(("hash", h + S)); c, _ = a.accept()
                with c:
                    c.settimeout(10)
                    for i in range(0, n, 32768): c.send(d[i:i + 32768], socket.MSG_MORE)
                    c.send(b""); r = c.recv(64)
            if r != hashlib.new(h, d).digest(): say(False, h, f"{n} bytes: resultado errado"); break
        else: say(True, h)
    except OSError as e: say(False, h, str(e))
def openssl(alg, key, iv, d):
    a = ["openssl", "enc", "-" + alg, "-K", key.hex(), "-nopad"] + (["-iv", iv.hex()] if iv else [])
    return subprocess.run(a, input=d, stdout=subprocess.PIPE, check=True, timeout=20).stdout
for drv, alg, ks, bs in (("cbc-aes", "aes-%d-cbc", (16, 24, 32), 16), ("ecb-aes", "aes-%d-ecb", (16, 24, 32), 16),
                         ("cbc-des3", "des-ede3-cbc", (24,), 8), ("ecb-des3", "des-ede3", (24,), 8)):
    for k in ks:
        name = f"{drv} {k * 8}"
        try:
            good = True
            for n in (4096, 32768):
                d, key = os.urandom(n), os.urandom(k); iv = os.urandom(bs) if "cbc" in drv else None
                want = openssl(alg % (k * 8) if "%" in alg else alg, key, iv, d)
                for op, src, exp in ((socket.ALG_OP_ENCRYPT, d, want), (socket.ALG_OP_DECRYPT, want, d)):
                    with socket.socket(socket.AF_ALG, socket.SOCK_SEQPACKET) as a:
                        a.bind(("skcipher", drv + S)); a.setsockopt(socket.SOL_ALG, socket.ALG_SET_KEY, key); c, _ = a.accept()
                        with c:
                            c.settimeout(10); c.sendmsg_afalg([src], op=op, **({"iv": iv} if iv else {})); r = b""
                            while len(r) < n: r += c.recv(n - len(r))
                    good &= r == exp
            say(good, name)
        except (OSError, subprocess.SubprocessError) as e: say(False, name, str(e))
try:
    cur = open("/sys/class/misc/hw_random/rng_current").read().strip()
    with open("/dev/hwrng", "rb", buffering=0) as f: r = f.read(512) + f.read(512)
    say(len(set(r)) > 100, "gerador aleatorio", f"{cur}, {len(r)} bytes")
except OSError as e: say(False, "gerador aleatorio", str(e))
sys.exit(bad)
