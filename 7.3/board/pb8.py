#!/usr/bin/python3 -I
# On 6.18: does the USB 2.0 hub (1a40:0101) need PB8? Drive it low, as 7.3 leaves it, and look. Always restores.
import fcntl, glob, os, struct, subprocess, sys, time
D = "/sys/bus/platform/drivers/reg-fixed-voltage"
def devs(): return subprocess.run(["lsusb"], capture_output=True, text=True, timeout=10).stdout
dev = [d for d in os.listdir(D) if d.endswith("usb-hub-power")]
chip = next((c for c in sorted(glob.glob("/sys/bus/gpio/devices/gpiochip*")) if "2000000.pinctrl" in os.path.realpath(c)), None)
if len(dev) != 1 or not chip: sys.exit(f"NAO TESTADO: regulador {dev}, chip {chip}")
before = devs(); print("antes:\n" + before)
if "1a40:0101" not in before: sys.exit("NAO TESTADO: o hub nao aparece nem antes")
ok = False; line = None
try:
    open(D + "/unbind", "w").write(dev[0]); time.sleep(1)
    with open("/dev/" + os.path.basename(chip), "rb") as f:
        r = bytearray(struct.pack("64I I 64B 32s I i", 40, *[0] * 63, 2, *[0] * 64, b"kt73-pb8", 1, 0))
        fcntl.ioctl(f, 0xC16CB403, r); line = struct.unpack_from("i", r, 360)[0]
    time.sleep(8); now = devs(); print("PB8 em 0 por 8 s:\n" + now)
    ids = lambda t: sorted(l.split("ID ", 1)[1] for l in t.splitlines() if "ID " in l)
    ok = "1a40:0101" in now and ids(now) == ids(before)
finally:
    if line is not None: os.close(line)
    try: open(D + "/bind", "w").write(dev[0])
    except OSError as e: print("rebind:", e)
time.sleep(3); print("depois:\n" + devs())
print("PB8 OK: o hub nao depende do pino" if ok else "PB8 FALHOU: o hub caiu"); sys.exit(0 if ok else 3)
