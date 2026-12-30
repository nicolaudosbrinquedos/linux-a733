# Uma partida do 7.3 que testa tudo

Arquivos: `atualizar.sh` troca, no 6.18, a imagem, o DTB, os módulos e as ferramentas do 7.3 instalados antes, e deixa
o 6.18 como padrão. `roteiro.sh` roda como root no 7.3, pelo serviço `kt73` (nome `roteiro`), sem ninguém no teclado,
e escreve uma linha por item: `OK`, `FALHOU` ou `VER` (uma pessoa olha ou escuta), com a prova. Saída em
`~/kt73/log/roteiro/`.

Critério de cada item:

| Item | Passa quando |
|---|---|
| GPU, PLL | registrador 0x020020E0 com VCO entre 1260 e 2520 MHz (esperado N 84, P0 2, 2016 MHz) |
| GPU, desktop e uso contínuo | nenhum reset do firmware no dmesg depois de 4 min de glmark2 |
| HDMI | conector `connected`, modo 1366x768 |
| Ethernet, Wi-Fi | link; Wi-Fi acha redes e perde menos de 5 % em 100 pacotes, se houver rede salva |
| Bluetooth | controlador aparece; a busca lista aparelhos |
| Endereços | iguais aos do 6.18 (`mac-6.18.txt`, gravado por `atualizar.sh`) |
| Som | pelo menos duas saídas em `aplay -l`; o tom de 440 Hz se ouve na TV e no fone |
| G2D, desentrelaçador | `/dev/g2d` existe; `kt-g2d` e `kt-di` comparam pixel a pixel e saem com 0 |
| Vídeo | arquivos `~/kt73/video-*` tocam por `drm_prime`, até 5 quadros perdidos, nenhum no decodificador |
| Criptografia | `kt_crypto.ko` compara cada algoritmo do sun8i-ce com o de software, dentro do kernel: 0 falhas |
| NPU | etnaviv acha o núcleo; `~/kt73/npu.sh`, se existir, sai com 0 |
| Câmera | `found the OV5647` no log; 40 quadros 1920x1080 NV12 com imagem que varia |
| 40 pinos | `/dev/i2c-0`, `/dev/i2c-1`, `ttyS7`, `ttyS8`, `spidev3.0` e `3.1` abrem; os canais PWM ligam |
| USB, SD, NVMe, relógio, gerador aleatório | hub 1a40:0101 presente; leituras diretas sem erro; HYM8563 com data válida; 4096 bytes do hwrng |

O DTB `opi4pro-73-tudo.dtb` é o da placa com `cam1-ov5647 i2c0 i2c1 spi3 uart7 uart8 pwm0 pwm2 pwm3 pwm4 pwm5 pwm6
pwm7 spwm2`. `Image-diag3` é a mesma fonte com o diagnóstico de partida (`kt73_trace`, `kt73_limit`, vigia de 16 s).
