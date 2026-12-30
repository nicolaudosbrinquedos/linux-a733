#!/bin/bash
# Replaces the old 7.3 (Image, DTB, modules, test tools) on the board, as root on the running 6.18. 6.18 stays the default.
# Stops before changing anything if a check fails. Undo everything: bash /usr/local/lib/kt73/uninstall.sh
set -euo pipefail
S=$(cd "$(dirname "$0")" && pwd); L=/usr/local/lib/kt73; H=/home/ubuntu/kt73; E=/boot/efi; V=7.3.11-a733; M=/usr/lib/modules
[ "$(id -u)" = 0 ]; case $(uname -r) in 6.18.*) ;; *) echo "nao estou no 6.18"; exit 1;; esac
cd "$S"; sha256sum -c --quiet SHA256SUMS; mountpoint -q $E; [ -d $L ]; [ -f $E/vmlinuz-73 ]
[ "$(df --output=avail -k $E | tail -1)" -gt 40000 ] || { echo "sem espaco na ESP"; exit 1; }
[ "$(df --output=avail -k /usr | tail -1)" -gt 500000 ] || { echo "sem espaco em /usr"; exit 1; }
rm -rf $M/.kt73; mkdir $M/.kt73; tar -C $M/.kt73 --no-same-owner -xf modules-$V.tar.xz
[ -d $M/.kt73/lib/modules/$V/kernel ]
rm -rf $M/$V; mv $M/.kt73/lib/modules/$V $M/$V; rm -rf $M/.kt73; depmod -a $V
cp Image-$V $E/vmlinuz-73.tmp; cmp Image-$V $E/vmlinuz-73.tmp; mv $E/vmlinuz-73.tmp $E/vmlinuz-73
cp opi4pro-73-base.dtb $E/opi4pro-73.dtb.tmp; mv $E/opi4pro-73.dtb.tmp $E/opi4pro-73.dtb
install -m 755 kt73-root roteiro.sh $L/; install -m 644 kt_crypto.ko opi4pro-73-*.dtb $L/
sed -i 's/^TimeoutStartSec=.*/TimeoutStartSec=1800/' /etc/systemd/system/kt73.service; systemctl daemon-reload
install -o ubuntu -g ubuntu -m 644 Image-diag3 opi4pro-73-tudo.dtb $H/
ip -br link > $H/mac-6.18.txt; chown ubuntu:ubuntu $H/mac-6.18.txt
sync; grep -nE 'default=|vmlinuz-73' $E/EFI/BOOT/grub.cfg; ls -la $E/vmlinuz-73 $E/opi4pro-73.dtb; modinfo -k $V -n g2d_sunxi aic8800_bsp ov5647_vin; echo ATUALIZADO
