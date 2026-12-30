// SPDX-License-Identifier: GPL-2.0
/* Compares every algorithm of sun8i-ce with the software one, inside the kernel. Loading always fails with -ECANCELED. */
#include <crypto/hash.h>
#include <crypto/skcipher.h>
#include <linux/module.h>
#include <linux/random.h>
#include <linux/scatterlist.h>
#include <linux/slab.h>

#define LEN 32768
static u8 *in, *a, *b;

static int hash(const char *name, unsigned int len, u8 *out)
{
	struct crypto_ahash *t = crypto_alloc_ahash(name, 0, 0);
	struct ahash_request *r;
	struct scatterlist sg;
	DECLARE_CRYPTO_WAIT(w);
	int ret;

	if (IS_ERR(t))
		return PTR_ERR(t);
	r = ahash_request_alloc(t, GFP_KERNEL);
	if (!r) {
		crypto_free_ahash(t);
		return -ENOMEM;
	}
	sg_init_one(&sg, in, len);
	ahash_request_set_callback(r, CRYPTO_TFM_REQ_MAY_BACKLOG | CRYPTO_TFM_REQ_MAY_SLEEP, crypto_req_done, &w);
	ahash_request_set_crypt(r, &sg, out, len);
	ret = crypto_wait_req(crypto_ahash_digest(r), &w);
	pr_info("KTC   %s = %s\n", name, crypto_ahash_driver_name(t));
	ahash_request_free(r);
	crypto_free_ahash(t);
	return ret;
}

static int cipher(const char *name, bool enc, unsigned int ks, u8 *src, u8 *dst)
{
	struct crypto_skcipher *t = crypto_alloc_skcipher(name, 0, 0);
	static const u8 key[32] = "0123456789abcdefFEDCBA9876543210";
	u8 iv[16] = "ivivivivIVIVIVI";
	struct skcipher_request *r;
	struct scatterlist s, d;
	DECLARE_CRYPTO_WAIT(w);
	int ret;

	if (IS_ERR(t))
		return PTR_ERR(t);
	ret = crypto_skcipher_setkey(t, key, ks);
	r = ret ? NULL : skcipher_request_alloc(t, GFP_KERNEL);
	if (r) {
		sg_init_one(&s, src, LEN);
		sg_init_one(&d, dst, LEN);
		skcipher_request_set_callback(r, CRYPTO_TFM_REQ_MAY_BACKLOG | CRYPTO_TFM_REQ_MAY_SLEEP, crypto_req_done, &w);
		skcipher_request_set_crypt(r, &s, &d, LEN, iv);
		ret = crypto_wait_req(enc ? crypto_skcipher_encrypt(r) : crypto_skcipher_decrypt(r), &w);
		skcipher_request_free(r);
	} else if (!ret) {
		ret = -ENOMEM;
	}
	crypto_free_skcipher(t);
	return ret;
}

static int __init kt_crypto_init(void)
{
	static const char * const h[][2] = {
		{ "md5-sun8i-ce", "md5-lib" }, { "sha1-sun8i-ce", "sha1-lib" }, { "sha224-sun8i-ce", "sha224-lib" },
		{ "sha256-sun8i-ce", "sha256-lib" }, { "sha384-sun8i-ce", "sha384-lib" }, { "sha512-sun8i-ce", "sha512-lib" },
	};
	/* driver, software name, key size */
	static const struct { const char *hw, *sw; unsigned int ks; } c[] = {
		{ "cbc-aes-sun8i-ce", "cbc-aes-ce", 16 }, { "cbc-aes-sun8i-ce", "cbc-aes-ce", 32 },
		{ "ecb-aes-sun8i-ce", "ecb-aes-ce", 16 }, { "ecb-aes-sun8i-ce", "ecb-aes-ce", 32 },
		{ "cbc-des3-sun8i-ce", "cbc(des3_ede-generic)", 24 }, { "ecb-des3-sun8i-ce", "ecb(des3_ede-generic)", 24 },
	};
	int i, r1, r2, bad = 0;

	in = kmalloc(LEN, GFP_KERNEL);
	a = kzalloc(LEN, GFP_KERNEL);
	b = kzalloc(LEN, GFP_KERNEL);
	if (!in || !a || !b)
		goto out;
	get_random_bytes(in, LEN);
	for (i = 0; i < ARRAY_SIZE(h); i++) {
		memset(a, 0, 64);
		memset(b, 1, 64);
		r1 = hash(h[i][0], 4096, a);
		r2 = hash(h[i][1], 4096, b);
		/* the digest size is what both wrote: compare up to the first untouched byte */
		{
			static const u8 sz[] = { 16, 20, 28, 32, 48, 64 };
			bool ok = !r1 && !r2 && !memcmp(a, b, sz[i]);

			pr_info("KTC %s %s (%d %d)\n", ok ? "OK" : "FALHOU", h[i][0], r1, r2);
			bad += !ok;
		}
	}
	for (i = 0; i < ARRAY_SIZE(c); i++) {
		bool ok;

		r1 = cipher(c[i].hw, true, c[i].ks, in, a);
		r2 = cipher(c[i].sw, true, c[i].ks, in, b);
		ok = !r1 && !r2 && !memcmp(a, b, LEN);
		r2 = cipher(c[i].hw, false, c[i].ks, a, b);
		ok = ok && !r2 && !memcmp(in, b, LEN);
		pr_info("KTC %s %s-%u (%d %d)\n", ok ? "OK" : "FALHOU", c[i].hw, c[i].ks * 8, r1, r2);
		bad += !ok;
	}
	pr_info("KTC fim, %d falhas\n", bad);
out:
	kfree(in);
	kfree(a);
	kfree(b);
	return -ECANCELED;
}
module_init(kt_crypto_init);
MODULE_DESCRIPTION("Test of sun8i-ce against the software algorithms");
MODULE_LICENSE("GPL");
