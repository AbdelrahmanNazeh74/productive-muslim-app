"""Fails when a 64-bit library in an APK or app bundle can't run on phones with
16 KB memory pages. The Play Store refuses such a file.

Usage: check_page_size.py path/to/app.aab
"""
import struct
import sys
import zipfile

bad = []
with zipfile.ZipFile(sys.argv[1]) as app:
    libraries = [
        name for name in app.namelist()
        if name.endswith(".so") and ("arm64-v8a" in name or "x86_64" in name)
    ]
    for name in libraries:
        data = app.read(name)
        if data[:4] != b"\x7fELF":
            continue
        table, = struct.unpack_from("<Q", data, 32)
        size, count = struct.unpack_from("<HH", data, 54)
        for i in range(count):
            at = table + i * size
            kind, = struct.unpack_from("<I", data, at)
            align, = struct.unpack_from("<Q", data, at + 48)
            if kind == 1 and align < 0x4000:  # PT_LOAD
                bad.append(f"{name}: {align:#x}")
                break

if not libraries:
    sys.exit("No 64-bit libraries found")
if bad:
    sys.exit("Not built for 16 KB pages:\n" + "\n".join(bad))
print(f"{len(libraries)} libraries are ready for 16 KB pages")
