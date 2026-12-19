"""Fetch the pinned checker sources for inspection. No code from them is run."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
LIST = ROOT/'evidence/kernel-sources.sha256'
CACHE = ROOT/'.build/kernel-sources'


def sources():
    seen = set()
    for line in LIST.read_text().splitlines():
        sha, url = line.split('  ')
        match = re.fullmatch(r'https://raw\.githubusercontent\.com/'
                             r'([\w.-]+/[\w.-]+/[0-9a-f]{40}/[\w./-]+)', url)
        if not match or not re.fullmatch('[0-9a-f]{64}', sha) or url in seen:
            raise ValueError(f'Bad or repeated source entry: {line}')
        seen.add(url)
        path = CACHE / match[1]
        if '..' in path.parts or not path.resolve().is_relative_to(CACHE.resolve()):
            raise ValueError(f'Invalid path: {url}')
        yield sha, url, path
    if not seen:
        raise ValueError('Empty checker source list')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--offline', action='store_true', help='recheck previously saved files')
    args = parser.parse_args()
    count = 0
    for sha, url, path in sources():
        if args.offline:
            data = path.read_bytes()
        else:
            data = subprocess.run(['curl', '-q', '-fsS', '--retry', '2', '--max-time', '60', url],
                                  check=True, stdout=subprocess.PIPE).stdout
        if hashlib.sha256(data).hexdigest() != sha:
            raise ValueError(f'Bytes differ: {url}')
        if not args.offline:
            path.parent.mkdir(parents=True, exist_ok=True)
            if path.exists() and path.read_bytes() != data:
                raise ValueError(f'Existing copy differs: {path}')
            if not path.exists():
                path.write_bytes(data)
        print('OK', path.relative_to(ROOT))
        count += 1
    print(f'{count} source files match. No checker was compiled or executed.')


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as err:
        sys.exit(str(err))
