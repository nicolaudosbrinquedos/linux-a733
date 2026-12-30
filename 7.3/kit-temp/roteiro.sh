#!/bin/bash
# One pass over everything on the board, as root on 7.3, with nobody at the keyboard. About 12 minutes.
# Each line: OK, FALHOU or VER (a person has to look or listen), the item, the evidence.
set -u
H=/home/ubuntu/kt73; L=/usr/local/lib/kt73; D=$H/log/roteiro; mkdir -p $D
bad=0; r() { echo "$1 | $2 | $3"; [ "$1" = FALHOU ] && bad=$((bad+1)); return 0; }
t() { local n=$1; shift; if "$@"; then r OK "$n" "${ev:-}"; else r FALHOU "$n" "${ev:-}"; fi; ev=; }
usr() { timeout -k 5 "$1" runuser -u ubuntu -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --pipe --wait -q "${@:2}"; }
gpuerr() { dmesg --color=never | grep -ciE 'context reset notification|FW stalled|did not go idle|powervr.*ERROR'; }
pll() { python3 -I - "$1" <<'P'
import mmap,os,struct,sys
o=int(sys.argv[1],16);f=os.open("/dev/mem",os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(f,4096,mmap.MAP_SHARED,mmap.PROT_READ,offset=0x02002000);v=struct.unpack("<I",m[o:o+4])[0]
n=(v>>8&255)+1;i=(v>>1&1)+1;p=(v>>20&7)+1;vco=24*n/i
print(f"reg {v:#010x} N={n} M1={i} P0={p} VCO={vco:g} saida={vco/p:g} MHz");sys.exit(not 1260<=vco<=2520)
P
}
case $(uname -r) in 7.3.*) ;; *) echo "nao estou no 7.3"; exit 1;; esac
mount | grep -q ' /sys/kernel/debug ' || mount -t debugfs none /sys/kernel/debug
echo "== inicio $(cut -d' ' -f1 /proc/uptime) s, $(uname -v)"
ev=$(pll e0); t "GPU, faixa da PLL" [ $? = 0 ]
ev="$(cat /sys/class/drm/card*-HDMI-A-1/status) $(head -1 /sys/class/drm/card*-HDMI-A-1/modes)"; t "HDMI, imagem" grep -q ^connected /sys/class/drm/card*-HDMI-A-1/status
g=$(gpuerr); ev="$g erros aos $(cut -d. -f1 /proc/uptime) s"; t "GPU, desktop iniciado" [ "$g" = 0 ]

echo "== rede, Wi-Fi, Bluetooth"
ev=$(ip -br addr show scope global | tr -s ' ' | tr '\n' ';'); t "Ethernet" bash -c 'for i in /sys/class/net/e*; do [ "$(cat $i/carrier 2>/dev/null)" = 1 ] && exit 0; done; exit 1'
w=$(ls /sys/class/net | grep -m1 '^wl'); grep -E 'clock|timing|signal' /sys/kernel/debug/mmc1/ios
ev="${w:-sem interface}"; t "Wi-Fi, interface" [ -n "$w" ]
if [ -n "$w" ]; then
  nmcli radio wifi on; nmcli dev wifi rescan ifname $w 2>/dev/null; sleep 8; n=$(nmcli -t -f BSSID dev wifi list ifname $w | wc -l); ev="$n redes"; t "Wi-Fi, busca" [ "$n" -gt 0 ]
  gw=$(ip route show dev $w default | awk '{print $3;exit}')
  if [ -n "$gw" ]; then ev=$(ping -I $w -c 100 -i 0.1 -s 1400 -q $gw | grep loss); t "Wi-Fi, 100 pacotes" grep -qE ' [0-4]% packet' <<<"$ev"; else r VER "Wi-Fi, conexao" "sem rede salva"; fi
fi
ev=$(timeout 10 bluetoothctl list | head -1); t "Bluetooth, controlador" [ -n "$ev" ]
if [ -n "$(timeout 5 bluetoothctl list)" ]; then timeout 5 bluetoothctl power on; timeout 14 bluetoothctl --timeout 10 scan on >/dev/null; ev="$(timeout 5 bluetoothctl devices | wc -l) aparelhos"; r VER "Bluetooth, busca" "$ev"; fi
ip -br link > $D/mac-7.3.txt; [ -f $H/mac-6.18.txt ] && { ev=$(diff <(awk '{print $1,$3}' $H/mac-6.18.txt | grep -E '^(e|wl)' | sort) <(awk '{print $1,$3}' $D/mac-7.3.txt | grep -E '^(e|wl)' | sort) | tr '\n' ' '); t "Enderecos iguais aos do 6.18" [ -z "$ev" ]; }

echo "== som"
aplay -l; n=$(aplay -l | grep -c '^card'); ev="$n saidas"; t "Som, HDMI e analogico" [ "$n" -ge 2 ]
for c in $(aplay -l | awk -F'[ :]' '/^card/{print $2}' | sort -u); do
  ev=$(timeout -k 2 12 speaker-test -D plughw:$c -c 2 -t sine -f 440 -l 1 2>&1 | tail -1); r VER "Som, tom na placa $c (ouvir)" "$ev"
done

echo "== video, G2D, desentrelacador, criptografia"
ev=$(ls /dev/g2d 2>&1); t "G2D, dispositivo" [ -e /dev/g2d ]
timeout -k 5 60 $L/kt-g2d > $D/g2d.txt 2>&1; c=$?; ev=$(tail -1 $D/g2d.txt); t "G2D, copia" [ $c = 0 ]
timeout -k 5 60 $L/kt-di > $D/di.txt 2>&1; c=$?; ev=$(tail -1 $D/di.txt); t "Desentrelacador" [ $c = 0 ]
for f in $H/video-*; do [ -f "$f" ] || continue
  usr 60 mpv --no-config --fs --hwdec=drm_prime --vo=dmabuf-wayland --length=25 --term-status-msg='ST ${hwdec-current} quadros ${estimated-frame-number} perdidos ${frame-drop-count}/${decoder-frame-drop-count}' "$f" > $D/${f##*/}.txt 2>&1
  ev=$(tr '\r' '\n' < $D/${f##*/}.txt | grep -a 'ST ' | tail -1 | sed 's/.*ST /ST /;s/\x1b.*//'); t "Video ${f##*/}" grep -qE 'drm.* perdidos [0-5]/0' <<<"$ev"
done
ev=$(pll 220 2>/dev/null); echo "VE0 (0x220): $ev"; grep -E 'pll-ve|pll-npu|pll-gpu0|npu|ve0' /sys/kernel/debug/clk/clk_summary
modprobe -a sun8i-ce des_generic md5; insmod $L/kt_crypto.ko 2>/dev/null; dmesg --color=never | grep KTC > $D/cripto.txt; ev=$(grep fim $D/cripto.txt | sed 's/.*KTC //'); t "Criptografia no kernel" grep -q ' 0 falhas' <<<"$ev"; grep FALHOU $D/cripto.txt

echo "== NPU"
ev=$(dmesg --color=never | grep -m1 -iE 'etnaviv.*model'); t "NPU, dispositivo" [ -n "$ev" ]
[ -x $H/npu.sh ] && { usr 120 $H/npu.sh > $D/npu.txt 2>&1; c=$?; ev=$(tail -1 $D/npu.txt); t "NPU, modelo" [ $c = 0 ]; }

echo "== camera"
ev=$(dmesg --color=never | grep -m1 'found the OV5647'); t "Camera, sensor responde" [ -n "$ev" ]
if [ -e /dev/video0 ]; then
  timeout -k 5 40 v4l2-ctl -d /dev/video0 -i 0 --set-fmt-video=width=1920,height=1080,pixelformat=NV12 --stream-mmap=4 --stream-count=40 --stream-to=$D/camera.nv12 > $D/camera.txt 2>&1
  ev=$(python3 -I -c 'import sys
d=open(sys.argv[1],"rb").read();s=1920*1080*3//2;q=d[-s:][:1920*1080:997];m=sum(q)/max(len(q),1);v=sum((x-m)**2 for x in q)/max(len(q),1);print(len(d)//s,"quadros, media %.0f, variancia %.0f"%(m,v));sys.exit(not(len(d)>=30*s and v>20))' $D/camera.nv12); c=$?; t "Camera, imagem" [ $c = 0 ]
  tail -c 3110400 $D/camera.nv12 > $D/camera-1.nv12; rm -f $D/camera.nv12
else r FALHOU "Camera, imagem" "sem /dev/video0"; fi

echo "== 40 pinos, SPI, USB, SD, relogio"
for b in 0 1; do ev=$(ls /dev/i2c-$b 2>&1); t "40 pinos, I2C$b" [ -e /dev/i2c-$b ]; done
for u in ttyS7 ttyS8; do ev=$(stty -F /dev/$u 115200 2>&1 && echo aberto); t "40 pinos, $u" [ "$ev" = aberto ]; done
for s in /dev/spidev3.0 /dev/spidev3.1; do ev=$(python3 -I -c 'import fcntl,sys;f=open(sys.argv[1],"rb+",buffering=0);print("escreveu",f.write(bytes(64)))' $s 2>&1 | tail -1); t "40 pinos, ${s#/dev/}" grep -q "escreveu 64" <<<"$ev"; done
for p in /sys/class/pwm/pwmchip*; do echo "$p $(cat $p/npwm) canais, $(readlink -f $p/device)"; done
q=0; tot=0; for p in /sys/class/pwm/pwmchip*; do i=0; while [ $i -lt $(cat $p/npwm) ]; do
  if echo $i > $p/export 2>/dev/null; then tot=$((tot+1)); (echo 1000000 > $p/pwm$i/period && echo 500000 > $p/pwm$i/duty_cycle && echo 1 > $p/pwm$i/enable) 2>/dev/null && q=$((q+1)); echo 0 > $p/pwm$i/enable 2>/dev/null; echo $i > $p/unexport; fi; i=$((i+1)); done; done
ev="$q de $tot canais ligaram"; t "40 pinos, PWM" [ $q -ge 7 ]
lsusb; ev="$(lsusb | wc -l) aparelhos"; t "USB, hub e portas" bash -c 'lsusb | grep -q 1a40:0101'
if ls /dev/mmcblk* >/dev/null 2>&1; then for d in /dev/mmcblk[0-9]; do ev=$(dd if=$d of=/dev/null bs=4M count=64 iflag=direct 2>&1 | tail -1); t "SD $d, leitura" grep -q copied <<<"$ev"; done; else r VER "SD" "sem cartao"; fi
ev="$(cat /sys/class/rtc/rtc0/name) $(cat /sys/class/rtc/rtc0/date 2>&1)"; t "Relogio HYM8563" grep -q "hym8563.*20[2-9]" <<<"$ev"
ev=$(dd if=/dev/nvme0n1 of=/dev/null bs=4M count=256 iflag=direct 2>&1 | tail -1); t "NVMe, leitura" grep -q copied <<<"$ev"
ev=$(dd if=/dev/hwrng bs=1024 count=4 2>/dev/null | wc -c); t "Gerador aleatorio" [ "$ev" = 4096 ]
ev=$(cat /sys/class/thermal/thermal_zone*/temp | tr '\n' ' '); r VER "Temperaturas" "$ev"
ev=$(cat /sys/devices/system/cpu/cpufreq/policy*/scaling_cur_freq | tr '\n' ' '); t "CPU, frequencias" [ $(ls -d /sys/devices/system/cpu/cpufreq/policy* | wc -l) -ge 2 ]

echo "== GPU sob uso, 4 minutos"
usr 250 bash -c 'timeout 230 glmark2-es2-wayland --annotate' > $D/glmark2.txt 2>&1
g=$(gpuerr); ev="$g erros, $(cut -d. -f1 /proc/uptime) s ligado, $(grep -c FPS $D/glmark2.txt) cenas"; t "GPU, uso continuo" [ "$g" = 0 ] ; ev=$(pll e0); echo "GPU: $ev"
dmesg --color=never > $D/dmesg.txt; cp /sys/kernel/debug/clk/clk_summary $D/clk.txt 2>/dev/null || cat /sys/kernel/debug/clk/clk_summary > $D/clk.txt
chown -R ubuntu:ubuntu $D; echo "== fim, $bad falhas"
