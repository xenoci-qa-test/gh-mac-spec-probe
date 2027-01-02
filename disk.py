import fcntl, os, shutil, struct, subprocess, sys
target = os.path.expanduser(sys.argv[1])
os.makedirs(target, exist_ok=True)
free = lambda: shutil.disk_usage(target).free
print("free before", free() // 10**6, "MB at", os.path.realpath(target), flush=True)
source = os.path.join(os.environ["RUNNER_TEMP"], "product.bin")
with open(source, "wb") as f:
    f.write(os.urandom(1 << 20) * 120)
held = []
size = free()
reserved = 0
while size >= 4 << 20 and len(held) < 200:
    path = os.path.join(target, "reserve-%d" % len(held))
    fd = os.open(path, os.O_CREAT | os.O_RDWR)
    try:
        got = struct.unpack("Iiqqq", fcntl.fcntl(fd, 42, struct.pack("Iiqqq", 4, 3, 0, size, 0)))[4]
        held.append((fd, path))
        reserved += got
    except OSError:
        os.close(fd)
        os.unlink(path)
        size //= 2
print("free now", free() // 10**6, "MB, reserved", reserved // 10**6, "MB in", len(held), "files", flush=True)
code = subprocess.run(["cp", source, os.path.join(target, "product.bin")]).returncode
for fd, path in held:
    os.close(fd)
    os.unlink(path)
for path in [os.path.join(target, "product.bin"), source]:
    if os.path.exists(path):
        os.unlink(path)
print("free after cleanup", free() // 10**6, "MB", flush=True)
sys.exit(code)
