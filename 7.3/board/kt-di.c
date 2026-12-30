// Deinterlacer test (BOB): one field of the output must be the input, the other one interpolated from it.
// SPDX-License-Identifier: GPL-2.0
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <linux/types.h>
#include <linux/dma-buf.h>
#include <linux/dma-heap.h>
#define CONFIG_SUNXI_DI_SINGEL_FILE 1
#define IS_ENABLED(x) x
#include "sunxi_di.h"
#define W 720
#define H 576
#define S (W * H * 3 / 2)
static int c, heap;
static int io(unsigned long r, void *a, const char *n)
{
	int e = ioctl(c, r, a);
	if (e) printf("FALHOU %s: retorno %d, %s\n", n, e, strerror(errno));
	return e;
}
static int mk(uint8_t **p)
{
	struct dma_heap_allocation_data a = { .len = S, .fd_flags = O_RDWR | O_CLOEXEC };
	if (ioctl(heap, DMA_HEAP_IOCTL_ALLOC, &a)) { perror("dma_heap"); exit(2); }
	*p = mmap(0, S, PROT_READ | PROT_WRITE, MAP_SHARED, a.fd, 0);
	if (*p == MAP_FAILED) { perror("mmap"); exit(2); }
	return a.fd;
}
static void sy(int fd, uint64_t f) { struct dma_buf_sync s = { f }; ioctl(fd, DMA_BUF_IOCTL_SYNC, &s); }
static struct di_fb fb(int fd)
{
	struct di_fb f = { .format = DRM_FORMAT_NV12, .dma_buf_fd = fd, .size = { W, H },
		.buf = { .cb_addr = W * H, .ystride = W, .cstride = W } };
	return f;
}
int main(void)
{
	uint8_t *i, *o; int bad = 0;
	c = open("/dev/deinterlace", O_RDWR); heap = open("/dev/dma_heap/system", O_RDWR);
	if (c < 0 || heap < 0) { perror(c < 0 ? "/dev/deinterlace" : "/dev/dma_heap/system"); return 2; }
	int fi = mk(&i), fo = mk(&o);
	struct di_version v = {0};
	if (!io(DI_IOC_GET_VERSION, &v, "versao")) printf("driver %u.%u.%u, bloco 0x%x\n", v.version_major, v.version_minor, v.version_patchlevel, v.ip_version);
	sy(fi, DMA_BUF_SYNC_START | DMA_BUF_SYNC_WRITE);
	/* even lines: a ramp; odd lines: flat 200. A deinterlaced picture must lose the comb. */
	for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) i[y * W + x] = y & 1 ? 200 : 40 + x / 8;
	memset(i + W * H, 128, W * H / 2);
	sy(fi, DMA_BUF_SYNC_END | DMA_BUF_SYNC_WRITE);
	for (int base = 0; base < 2; base++) {
		struct di_timeout_ns t = { 500000000ull, 500000000ull };
		struct di_size sz = { W, H }; struct di_rect cr = { 0, 0, W, H };
		struct di_dit_mode dm = { DI_DIT_INTP_MODE_BOB, DI_DIT_OUT_1FRAME };
		struct di_tnr_mode tn = { 0, 0 }; struct di_fmd_enable fe = { 0 };
		struct di_process_fb_arg a = { .is_interlace = 1, .top_field_first = 1, .base_field = base, .in_fb0 = fb(fi), .out_dit_fb0 = fb(fo) };
		a.in_fb0_nf = a.in_fb1 = a.in_fb2 = a.in_fb1_nf = a.in_fb2_nf = a.out_dit_fb1 = a.out_tnr_fb0 = (struct di_fb){ .dma_buf_fd = -1 };
		sy(fo, DMA_BUF_SYNC_START | DMA_BUF_SYNC_WRITE); memset(o, 0, S); sy(fo, DMA_BUF_SYNC_END | DMA_BUF_SYNC_WRITE);
		if (io(DI_IOC_RESET, 0, "reset") || io(DI_IOC_SET_TIMEOUT, &t, "timeout") || io(DI_IOC_SET_VIDEO_SIZE, &sz, "tamanho") ||
		    io(DI_IOC_SET_VIDEO_CROP, &cr, "recorte") || io(DI_IOC_SET_DIT_MODE, &dm, "modo") || io(DI_IOC_SET_TNR_MODE, &tn, "tnr") ||
		    io(DI_IOC_SET_FMD_ENABLE, &fe, "fmd") || io(DI_IOC_CHECK_PARA, 0, "parametros") || io(DI_IOC_PROCESS_FB, &a, "processar"))
			{ bad = 1; continue; }
		sy(fo, DMA_BUF_SYNC_START | DMA_BUF_SYNC_READ);
		long e[2] = {0}, comb = 0, n = 0;
		for (int y = 8; y < H - 8; y++) for (int x = 8; x < W - 8; x++) {
			e[y & 1] += abs(o[y * W + x] - i[y * W + x]);
			comb += abs(o[y * W + x] - o[(y + 1) * W + x]); n++;
		}
		sy(fo, DMA_BUF_SYNC_END | DMA_BUF_SYNC_READ);
		double ep = 2.0 * e[0] / n, od = 2.0 * e[1] / n, cb = (double)comb / n, best = ep < od ? ep : od;
		int ok = best < 2 && cb < 4;
		printf("%s campo base %d: erro nas linhas pares %.2f, impares %.2f, serrilhado restante %.2f (entrada %.1f)\n",
		       ok ? "OK" : "FALHOU", base, ep, od, cb, 200 - 40 - 44.5);
		bad |= !ok;
	}
	return bad;
}
