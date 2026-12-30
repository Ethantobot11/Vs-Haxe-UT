import struct, zlib

signature = b'\x89PNG\r\n\x1a\n'

def make_chunk(ctype, data):
    length = struct.pack('>I', len(data))
    crc = zlib.crc32(ctype + data) & 0xFFFFFFFF
    return length + ctype + data + struct.pack('>I', crc)

width, height = 256, 128
ihdr_data = struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)

scanlines = []
for y in range(height):
    scanline = b'\x00'  # filter: none
    for x in range(width):
        r = x
        g = y
        b = 128
        scanline += bytes([r, g % 256, b])
    scanlines.append(scanline)
raw = b''.join(scanlines)

compressed = zlib.compress(raw)
iend_data = b''

png = signature
png += make_chunk(b'IHDR', ihdr_data)
png += make_chunk(b'IDAT', compressed)
png += make_chunk(b'IEND', iend_data)

with open('assets/assets/resources/banner.png', 'wb') as f:
    f.write(png)

print(f'Created banner.png: {len(png)} bytes')
print(f'First 16 bytes: {png[:16].hex()}')
