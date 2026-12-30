#!/usr/bin/python3 -I
# usage: grubedit.py <original grub.cfg> <output> 73|618 [extra kernel arguments]
# 73: 7.3 is the first entry, 30 s menu. 618: 6.18 stays first, 7.3 is the last entry of the board.
import sys
src, out, first = sys.argv[1:4]; extra = " ".join(sys.argv[4:])
s = open(src).read()
A = '    set timeout=3\n    set timeout_style=menu\n'
B = '      devicetree /dtb/sun60i-a733-orangepi-4-pro-gpu1008.dtb\n    }\n'
if s.count(A) != 1 or s.count(B) != 1 or "vmlinuz-73" in s: sys.exit("grub.cfg diferente do esperado: nada mudou")
E73 = f'''    menuentry "Ubuntu - Linux 7.3 - $a733_board" {{
      linux /vmlinuz-73 $a733_args $a733_extra loglevel=7 plymouth.enable=0 rootwait=60 earlycon=uart8250,mmio32,0x02500000{" " + extra if extra else ""}
      devicetree /opi4pro-73.dtb
    }}
'''
EXIT = '''    # Way back without a keyboard: a file usar-618 on a USB stick (or on this partition) selects 6.18.
    if [ -f /usar-618 ]; then set default=1; fi
    for d in (hd0,msdos1) (hd1,msdos1) (hd2,msdos1) (hd0,gpt1) (hd1,gpt1) (hd2,gpt1) (hd0) (hd1) (hd2); do
      if [ -f $d/usar-618 ]; then set default=1; fi
    done
'''
if first == "73": s = s.replace(A, A.replace("=3\n", "=30\n") + EXIT + E73)
else: s = s.replace(B, B + E73).replace(A, A.replace("=3\n", "=10\n"))
open(out, "w").write(s)
