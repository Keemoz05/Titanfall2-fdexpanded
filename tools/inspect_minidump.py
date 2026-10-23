"""Read module names, exception registers and stack addresses without changing a dump."""
import argparse
import struct
from pathlib import Path


def inspect(path):
    raw = Path(path).read_bytes()
    def unpack(fmt, at):
        return struct.unpack_from('<' + fmt, raw, at)
    if raw[:4] != b'MDMP':
        raise ValueError('Not a Windows minidump')
    count, directory = unpack('II', 8)
    streams = {unpack('III', directory + i * 12)[0]: unpack('III', directory + i * 12)[1:] for i in range(count)}
    def string(at):
        length, = unpack('I', at)
        return raw[at + 4:at + 4 + length].decode('utf-16-le')
    modules = []
    _, at = streams[4]
    count, = unpack('I', at)
    for i in range(count):
        base, size, _, _, name = unpack('QIIII', at + 4 + i * 108)
        modules.append((base, size, string(name)))
    def address(value):
        for base, size, name in modules:
            if base <= value < base + size:
                return f'{Path(name).name}+0x{value-base:x}'
        return hex(value)
    _, exception = streams[6]
    thread, = unpack('I', exception)
    code, = unpack('I', exception + 8)
    fault, = unpack('Q', exception + 24)
    _, context = unpack('II', exception + 160)
    rsp, = unpack('Q', context + 152)
    print(f'Thread {thread}; exception {hex(code)} at {address(fault)}; RSP {hex(rsp)}')
    # Northstar leaves thread stack RVAs empty and records memory separately.
    _, memory = streams[5]
    count, = unpack('I', memory)
    for i in range(count):
        start, size, location = unpack('QII', memory + 4 + i * 16)
        if not start <= rsp < start + size:
            continue
        first = max(0, rsp - start)
        for offset in range(first, min(size - 8, first + 2048), 8):
            value, = unpack('Q', location + offset)
            label = address(value)
            if '+' in label:
                print(f'  stack+0x{offset-first:x}: {label}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('dump')
    inspect(parser.parse_args().dump)
