import ctypes, fcntl, os, shutil, struct, subprocess, sys
target = os.path.expanduser(sys.argv[1])
os.makedirs(target, exist_ok=True)
free = lambda: shutil.disk_usage(target).free
print("free before", free() // 10**6, "MB at", os.path.realpath(target), flush=True)
source = os.path.join(os.environ["RUNNER_TEMP"], "product.bin")
with open(source, "wb") as f:
    f.write(os.urandom(1 << 20) * 120)
balloons = []
size = free()
while size > 4 << 20 and len(balloons) < 400:
    path = os.path.join(target, "reserve-%d" % len(balloons))
    fd = os.open(path, os.O_CREAT | os.O_RDWR)
    try:
        fcntl.fcntl(fd, 42, struct.pack("Iiqqq", 4, 3, 0, min(size, free()), 0))
        balloons.append(path)
    except OSError:
        os.unlink(path)
        size //= 2
    finally:
        os.close(fd)
    if free() < 8 << 20:
        break
print("free now", free() // 10**6, "MB, reserved files", len(balloons), flush=True)
code = subprocess.run(["cp", source, os.path.join(target, "product.bin")]).returncode
for path in [*balloons, os.path.join(target, "product.bin"), source]:
    if os.path.exists(path):
        os.unlink(path)
print("free after cleanup", free() // 10**6, "MB", flush=True)
sys.exit(code)
