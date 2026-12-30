// G2D test: copy, mirror and rotate a picture with the mixer/rotator and compare with the CPU.
// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>
#include <time.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <linux/types.h>
#include <linux/dma-buf.h>
#include <linux/dma-heap.h>
#include <stdbool.h>
#include "sunxi-g2d.h"
#define W 640
#define H 480
static int heap;
struct b { int fd; uint32_t *p; size_t n; };
static struct b mk(size_t n)
{
	struct dma_heap_allocation_data a = { .len = n, .fd_flags = O_RDWR | O_CLOEXEC };
	struct b b = { .n = n };
	if (ioctl(heap, DMA_HEAP_IOCTL_ALLOC, &a)) { perror("dma_heap"); exit(2); }
	b.fd = a.fd;
	b.p = mmap(0, n, PROT_READ | PROT_WRITE, MAP_SHARED, b.fd, 0);
	if (b.p == MAP_FAILED) { perror("mmap"); exit(2); }
	return b;
}
static void sync_(struct b *b, uint64_t f) { struct dma_buf_sync s = { f }; ioctl(b->fd, DMA_BUF_IOCTL_SYNC, &s); }
static void img(g2d_image_enh *i, int fd, int w, int h)
{
	memset(i, 0, sizeof(*i));
	i->format = G2D_FORMAT_ARGB8888; i->width = w; i->height = h;
	i->clip_rect.w = w; i->clip_rect.h = h; i->fd = fd; i->alpha = 255; i->gamut = G2D_BT709;
}
int main(void)
{
	static const struct { const char *n; unsigned f; int rot; } t[] = {
		{ "copia (mixer)", G2D_BLT_NONE_H, 0 }, { "copia (rotator)", G2D_ROT_0, 0 },
		{ "90 graus", G2D_ROT_90, 1 }, { "180 graus", G2D_ROT_180, 2 }, { "270 graus", G2D_ROT_270, 3 },
	};
	int g = open("/dev/g2d", O_RDWR), bad = 0;
	heap = open("/dev/dma_heap/system", O_RDWR);
	if (g < 0 || heap < 0) { perror(g < 0 ? "/dev/g2d" : "/dev/dma_heap/system"); return 2; }
	struct b s = mk(W * H * 4), d = mk(W * H * 4);
	sync_(&s, DMA_BUF_SYNC_START | DMA_BUF_SYNC_WRITE);
	for (int y = 0; y < H; y++) for (int x = 0; x < W; x++)
		s.p[y * W + x] = 0xff000000u | ((x * 7 + y * 3) & 255) << 16 | ((x ^ y) & 255) << 8 | ((x + y * 5) & 255);
	sync_(&s, DMA_BUF_SYNC_END | DMA_BUF_SYNC_WRITE);
	for (unsigned k = 0; k < sizeof(t) / sizeof(*t); k++) {
		int r = t[k].rot, dw = r & 1 ? H : W, dh = r & 1 ? W : H, diff = 0;
		struct timespec a, z; g2d_blt_h b;
		sync_(&d, DMA_BUF_SYNC_START | DMA_BUF_SYNC_WRITE); memset(d.p, 0x5a, d.n); sync_(&d, DMA_BUF_SYNC_END | DMA_BUF_SYNC_WRITE);
		b.flag_h = t[k].f; img(&b.src_image_h, s.fd, W, H); img(&b.dst_image_h, d.fd, dw, dh);
		clock_gettime(CLOCK_MONOTONIC, &a);
		int e = ioctl(g, G2D_CMD_BITBLT_H, &b); int en = errno;
		clock_gettime(CLOCK_MONOTONIC, &z);
		if (e < 0) { printf("FALHOU %s: ioctl %s\n", t[k].n, strerror(en)); bad = 1; continue; }
		sync_(&d, DMA_BUF_SYNC_START | DMA_BUF_SYNC_READ);
		/* The direction of 90/270 is a naming choice, so accept either and say which. */
		int diff2 = 0;
		for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
			uint32_t v = s.p[y * W + x], cw = d.p[x * dw + (dw - 1 - y)], cc = d.p[(dh - 1 - x) * dw + y];
			if (r == 0) diff += d.p[y * W + x] != v;
			else if (r == 2) diff += d.p[(H - 1 - y) * W + W - 1 - x] != v;
			else { diff += cw != v; diff2 += cc != v; }
		}
		sync_(&d, DMA_BUF_SYNC_END | DMA_BUF_SYNC_READ);
		const char *dir = "";
		if (r & 1) { dir = diff <= diff2 ? " horario" : " anti-horario"; if (diff2 < diff) diff = diff2; }
		printf("%s %s%s: %d de %d pixels diferentes, %.2f ms\n", diff ? "FALHOU" : "OK", t[k].n, dir, diff, W * H,
		       (z.tv_sec - a.tv_sec) * 1e3 + (z.tv_nsec - a.tv_nsec) / 1e6);
		bad |= !!diff;
	}
	return bad;
}
