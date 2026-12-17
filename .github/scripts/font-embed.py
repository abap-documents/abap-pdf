#!/usr/bin/env python3
"""font-embed - the built-in font of zabaputil_cl_util_pdf_font_emb.

PDF/A wants every font embedded, and a program that reads no file still
has to hand one to zabaputil_cl_util_pdf_font_ttf. This script makes the
font that the class zabaputil_cl_util_pdf_font_emb returns: DejaVu Sans
and DejaVu Sans Bold, cut down to the characters of the Latin languages of
Europe and of an invoice, written into the class as base64 literals
between its generated markers.

    python3 .github/scripts/font-embed.py            write the class
    python3 .github/scripts/font-embed.py --check    compare, exit 1 if not in step
    ... --zip <file>                                 use a downloaded release

The release is downloaded at a pinned version and checked against its
sha256; fontTools is pinned as well (`pip install fonttools==4.60.1`) -
another version may write other bytes. The workflow pdf_validate.yaml runs
it with --check. The original file is not part of this repository; its
licence is in LICENSES-THIRD-PARTY.txt.
"""
import argparse
import base64
import hashlib
import io
import pathlib
import sys
import urllib.request
import zipfile

FONTTOOLS_VERSION = '4.60.1'
RELEASE_URL = ('https://github.com/dejavu-fonts/dejavu-fonts/releases/download/'
               'version_2_37/dejavu-fonts-ttf-2.37.zip')
RELEASE_SHA256 = '7576310b219e04159d35ff61dd4a4ec4cdba4f35c00e002a136f00e96a908b0a'
FONTS = [
    ('regular', 'dejavu-fonts-ttf-2.37/ttf/DejaVuSans.ttf'),
    ('bold', 'dejavu-fonts-ttf-2.37/ttf/DejaVuSans-Bold.ttf'),
]

# The characters kept: Basic Latin, Latin-1, Latin Extended-A (every Latin
# language of the EU but Romanian's comma below), the comma-below letters of
# Romanian, what WinAnsiEncoding has beyond them (so a text that a standard
# font can write, this one can too), and the punctuation of an invoice.
UNICODES = [
    (0x0020, 0x007E),  # Basic Latin
    (0x00A0, 0x00FF),  # Latin-1 Supplement
    (0x0100, 0x017F),  # Latin Extended-A
    (0x0192, 0x0192),  # florin (WinAnsi)
    (0x0218, 0x021B),  # S and T with comma below (Romanian)
    (0x02C6, 0x02C7),  # circumflex, caron
    (0x02D8, 0x02DD),  # breve, dot above, ring, ogonek, small tilde, double acute
    (0x2009, 0x2009),  # thin space
    (0x2011, 0x2011),  # non-breaking hyphen
    (0x2013, 0x2014),  # en dash, em dash
    (0x2018, 0x201A),  # single quotes
    (0x201C, 0x201E),  # double quotes
    (0x2020, 0x2022),  # daggers, bullet
    (0x2026, 0x2026),  # ellipsis
    (0x202F, 0x202F),  # narrow no-break space (French)
    (0x2030, 0x2030),  # per mille
    (0x2039, 0x203A),  # single guillemets
    (0x20AC, 0x20AC),  # euro sign
    (0x2122, 0x2122),  # trade mark
    (0x2212, 0x2212),  # minus sign
]

CLASS_FILE = (pathlib.Path(__file__).resolve().parents[2] /
              'src' / 'zabaputil_cl_util_pdf_font_emb.clas.abap')
BEGIN = '  " BEGIN GENERATED - .github/scripts/font-embed.py, do not edit by hand'
END = '  " END GENERATED'
CHARS_PER_LINE = 100


def release(zip_path):
    if zip_path:
        data = pathlib.Path(zip_path).read_bytes()
    else:
        with urllib.request.urlopen(RELEASE_URL) as response:
            data = response.read()
    digest = hashlib.sha256(data).hexdigest()
    if digest != RELEASE_SHA256:
        sys.exit(f'font-embed: the release has the sha256 {digest}, expected {RELEASE_SHA256}')
    return zipfile.ZipFile(io.BytesIO(data))


def subset(original):
    from fontTools import subset as ft_subset
    from fontTools.ttLib import TTFont

    options = ft_subset.Options()
    # no OpenType layout: the PDF classes do not shape
    options.layout_features = []
    options.drop_tables += ['GDEF', 'GPOS', 'GSUB', 'MATH', 'gasp', 'kern', 'FFTM']
    # no hinting: what a PDF viewer at any size does not need, and a third
    # of the size
    options.hinting = False
    # every name - the copyright, trademark and licence records with them
    options.name_IDs = ['*']
    options.name_languages = ['*']
    options.notdef_outline = True
    options.glyph_names = False
    options.recalc_timestamp = False
    font = TTFont(io.BytesIO(original), recalcTimestamp=False)
    subsetter = ft_subset.Subsetter(options=options)
    subsetter.populate(unicodes=[c for low, high in UNICODES for c in range(low, high + 1)])
    subsetter.subset(font)
    out = io.BytesIO()
    font.save(out)
    return out.getvalue()


def method(name, data, original_sha256):
    text = base64.b64encode(data).decode('ascii')
    lines = [f'  METHOD {name}_base64.',
             '',
             f'    " {len(data)} bytes; of a file with the sha256 {original_sha256}']
    for off in range(0, len(text), CHARS_PER_LINE):
        lines.append(f'    INSERT `{text[off:off + CHARS_PER_LINE]}` INTO TABLE result.')
    lines += ['', '  ENDMETHOD.', '']
    return lines


def generated(zip_path):
    archive = release(zip_path)
    lines = [BEGIN, '']
    sizes = []
    for name, member in FONTS:
        original = archive.read(member)
        data = subset(original)
        sizes.append((name, len(data)))
        lines += method(name, data, hashlib.sha256(original).hexdigest())
    lines.append(END)
    return lines, sizes


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--zip')
    args = parser.parse_args()

    import fontTools
    if fontTools.version != FONTTOOLS_VERSION:
        sys.exit(f'font-embed: fontTools {fontTools.version} - pip install fonttools=={FONTTOOLS_VERSION}')

    source = CLASS_FILE.read_text(encoding='utf-8').split('\n')
    try:
        start = source.index(BEGIN)
        end = source.index(END, start)
    except ValueError:
        sys.exit(f'font-embed: {CLASS_FILE.name} has no generated markers')
    lines, sizes = generated(args.zip)
    result = '\n'.join(source[:start] + lines + source[end + 1:])

    for name, size in sizes:
        print(f'font-embed: {name} {size} bytes')
    if args.check:
        if result != '\n'.join(source):
            sys.exit(f'font-embed: {CLASS_FILE.name} is not what the script writes - run it and commit the class')
        print(f'font-embed: {CLASS_FILE.name} is in step')
        return
    CLASS_FILE.write_text(result, encoding='utf-8')
    print(f'font-embed: {CLASS_FILE.name} written')


if __name__ == '__main__':
    main()
