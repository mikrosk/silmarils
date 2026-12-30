#!/usr/bin/env python3
"""Makes the patched programs of all games from the originals and the code in the folders beside it.

    ./patch.py FOLDER_WITH_ORIGINALS OUTPUT_FOLDER

The checksums of the originals tell which game it is.
Needs vasmm68k_mot (http://sun.hasenbraten.de/vasm) in the PATH."""
import hashlib, os, subprocess, sys

# folder of the game: (kind of engine = folder in shared/, originals and their md5,
#                      programs (new, original, source), scripts (the same),
#                      text, data and BSS of the unpacked program if the original is packed)
START = ('START.PRG', 'START.PRG', 'start.s')
START040 = ('START040.PRG', 'START040.PRG', 'start040.s')
GAMES = {
    'ishar1':    ('disk', {'START.PRG': '6aef2f3d5866e0fadef2b74b986f05fc'}, [START], [], (0x10778, 0x2ec, 0x1114)),
    'ishar2':    ('disk', {'START.PRG': 'fa17dc511faab8b4e78b1f2239375cba'}, [START], [], (0x10c20, 0x2e8, 0x1114)),
    'ishar3':    ('disk', {'START.PRG': 'b066b29602d0275492c9454d85c9e5c2'}, [START], [], None),
    'ishar3_cd': ('cd', {'START.PRG': 'a7c21c310f898f963729cd2dc5a58145',
                         'START040.PRG': '199f4c6df1d256f826dd345c3054dfb9',
                         'MAIN.FO': '59a726c7e1215d8f9f37fc0c67a25f05'},
                  [START, START040], [('MAIN.FO', 'MAIN.FO', 'main_fo.s')], None),
    'robinson':  ('disk', {'START.PRG': 'c21fc219ffde46843df1a8359a41892e'},
                  [START, ('START060.PRG', 'START.PRG', 'start060.s')], [], None),
    'robinson_cd': ('cd', {'START.PRG': '39cdbc8832f2de296eba9d6ddd6534d8',
                           'START040.PRG': '9b1172863d6df01fc4c9ed2d65bd576f'},
                    [START, START040, ('START060.PRG', 'START040.PRG', 'start060.s')], [], None),
}
PACKED = 0x26                       # packed program: offset in the text segment
FLAGS = 0x27                        # program flags: fastload, program and heap in TT RAM,
                                    # memory protection: supervisor mode may access it
HEADER = 28                         # file header; the text segment follows


def md5(file):
    return hashlib.md5(file).hexdigest()


def read(folder, name):
    path = os.path.join(folder, name)
    return open(path, 'rb').read() if os.path.isfile(path) else b''


def assemble(game, engine, source, code):
    """Assembles <game>/<source>, returns pieces of code: [(address, bytes)]"""
    here = os.path.dirname(os.path.abspath(__file__))
    shared = os.path.join(here, 'shared')
    if subprocess.run(['vasmm68k_mot', '-quiet', '-no-opt', '-Fsrec', '-s37', '-I' + os.path.join(shared, engine),
                       '-I' + shared, '-o', code, source], cwd=os.path.join(here, game)).returncode:
        sys.exit('the assembler reports errors, nothing is written')
    # a text file of S-records: S3, length, address, data, checksum
    records = [bytes.fromhex(line[4:]) for line in open(code) if line.startswith('S3')]
    os.remove(code)
    pieces = []
    for record in records:
        address, data = int.from_bytes(record[:4], 'big'), record[4:-1]
        if pieces and pieces[-1][0] + len(pieces[-1][1]) == address:
            pieces[-1] = pieces[-1][0], pieces[-1][1] + data
        else:
            pieces.append((address, data))
    return pieces


def patch(program, pieces):
    """Copies the pieces into the program"""
    original = bytes(program)
    for address, data in pieces:
        program[HEADER + address:HEADER + address + len(data)] = data

    # Relocation table: offset of the first address (long), then the distances to the next
    # ones (bytes; 1 = go on by 254, 0 = end). Pieces of more than 16 bytes are whole routines:
    # an entry there stays only if the original's address is still at its place. In a shorter
    # piece it stays if an address inside the program is there, not instructions.
    routines = [(address, address + len(data)) for address, data in pieces if len(data) > 16]
    text, data, bss = (int.from_bytes(program[at:at + 4], 'big') for at in (2, 6, 10))
    start = HEADER + text + data
    table = program[start:start + 4]
    address = last = int.from_bytes(table, 'big')
    for distance in program[start + 4:]:
        if distance == 0:
            break
        address += 254 if distance == 1 else distance
        place = slice(HEADER + address, HEADER + address + 4)
        if any(first <= address < end for first, end in routines):
            stays = program[place] == original[place]
        else:
            stays = int.from_bytes(program[place], 'big') < text + data + bss
        if distance != 1 and stays:
            table += b'\1' * ((address - last - 1) // 254)
            table.append((address - last - 1) % 254 + 1)
            last = address
    program[start:] = table.ljust(len(program) - start, b'\0')
    program[22:26] = FLAGS.to_bytes(4, 'big')


def unpack(file, sizes):
    """Returns the unpacked program (Ishar 1 and 2 are packed). Packed data: 1 to 127 = so many bytes follow; 128 to 255 and
    a second byte = copy of earlier ones; 0 = end."""
    program = bytearray(file[:2]) + b''.join(size.to_bytes(4, 'big') for size in sizes) + bytes(14)
    position = HEADER + PACKED
    while file[position]:
        code = file[position]
        if code < 128:
            program += file[position + 1:position + 1 + code]
            position += 1 + code
        else:
            start = len(program) - 2048 + ((code & 0xe0) << 3 | file[position + 1])
            for i in range((code & 31) + 3):
                program.append(program[start + i])
            position += 2
    return program


def remove_symbols(file):
    """Returns the program without its symbol table, if there is one behind the data segment"""
    text, data, symbols = (int.from_bytes(file[at:at + 4], 'big') for at in (2, 6, 14))
    end = HEADER + text + data
    return bytearray(file[:14] + bytes(4) + file[18:end] + file[end + symbols:])


def unpack_script(file):
    """Unpacks a main script (.FO file). Its header: kind of packing and length of the file
    (long), type (word), sizes of the game's tables (16 bytes), sizes of the distances
    below (8 bytes). The rest is a stream of bits, highest bit of a byte first."""
    bits = ''.join(format(byte, '08b') for byte in file[30:])
    size = int.from_bytes(file[1:4], 'big') - 22
    script, position = bytearray(), 0

    def number(length):
        nonlocal position
        position += length
        return int(bits[position - length:position], 2)

    def count(length):              # the highest number means: add the next one
        total = digit = number(length)
        while digit == (1 << length) - 1:
            digit = number(length)
            total += digit
        return total

    while len(script) < size:
        if number(1):               # new bytes
            script += bytes(number(8) for _ in range(count(2) + 1))
            if len(script) >= size:
                break
        kind = number(3)            # then a copy of earlier ones
        distance = number(file[22 + kind]) + 1
        for _ in range((kind & 3 or count(3) + 4) + 1):
            script.append(script[-distance])
    return file[:22], script[:size]


def patch_script(file, pieces):
    """Returns the script with the pieces copied into it. It is stored without packing,
    which the game knows as kind 1."""
    header, script = unpack_script(file)
    for address, data in pieces:
        script[address:address + len(data)] = data
    return b'\1' + (len(header) + len(script)).to_bytes(3, 'big') + header[4:] + script


if len(sys.argv) != 3:
    sys.exit(__doc__)
originals, output = map(os.path.abspath, sys.argv[1:])
for game, (engine, sums, programs, scripts, sizes) in GAMES.items():
    if all(md5(read(originals, name)) == sums[name] for name in sums):
        break
else:
    sys.exit(originals + ' does not have the originals of any of the games: ' + ', '.join(GAMES))
os.makedirs(output, exist_ok=True)
for name in sums:
    if md5(read(output, name)) == sums[name]:
        sys.exit(os.path.join(output, name) + ' is an original, it is not overwritten')

results = {}
for name, original, source in programs + scripts:
    pieces = assemble(game, engine, source, os.path.join(output, name + '.s37'))
    file = read(originals, original)
    if (name, original, source) in scripts:
        results[name] = patch_script(file, pieces)
    else:
        results[name] = unpack(file, sizes) if sizes else remove_symbols(file)
        patch(results[name], pieces)
print(game)
for name, result in results.items():
    open(os.path.join(output, name), 'wb').write(result)
    print('%s: %d bytes, md5 %s' % (name, len(result), md5(result)))
