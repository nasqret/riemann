"""Offline cross-check of the published site, the manifest and the ZIP."""
from hashlib import file_digest
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
BUNDLE = 'downloads/riemann.zip'


def require(ok, message):
    if not ok:
        raise ValueError(message)


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.ids = set()
        self.links = []
        self.feed((ROOT / path).read_text())
        self.close()

    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key == 'id':
                require(value not in self.ids, f'Duplicate ID {value}')
                self.ids.add(value)
            if key in ['href', 'src'] and not urlsplit(value).scheme:
                require(not value.startswith('/'), f'Root link {value} breaks project URLs')
                self.links.append(value)


def main():
    pages = {name: Page(name) for name in ['index.html', 'kernels.html']}
    files = {}
    manifest = ROOT/'SHA256SUMS'
    for entry in manifest.read_text().splitlines():
        sha, name = entry.split('  ')
        require(name not in files and (ROOT/name).resolve().is_relative_to(ROOT), name)
        files[name] = sha
    for name, page in pages.items():
        other = next(x for x in pages if x != name)
        require(other in page.links, f'{name} needs a direct link to {other}')
        for link in page.links:
            target = urlsplit(link)
            path = unquote(target.path) or name
            require(path in files or path in (BUNDLE, manifest.name), f'{name} → {link}')
            if path in pages and target.fragment:
                require(unquote(target.fragment) in pages[path].ids, f'{name} → {link}')
    print(f'{sum(len(p.links) for p in pages.values())} local HTML references resolve')
    with ZipFile(ROOT/BUNDLE) as archive:
        names = ['riemann/'+f for f in [*files, manifest.name]]
        require(sorted(names) == sorted(archive.namelist()), 'Unexpected ZIP contents')
        require(archive.read('riemann/SHA256SUMS') == manifest.read_bytes(), 'Different manifest')
        for path, sha in files.items():
            with (ROOT/path).open('rb') as local, archive.open('riemann/'+path) as saved:
                require(file_digest(local, 'sha256').hexdigest() == sha, f'Disk mismatch {path}')
                require(file_digest(saved, 'sha256').hexdigest() == sha, f'ZIP mismatch {path}')
    print(f'{len(files)} files match on disk and in {BUNDLE}')


if __name__ == '__main__':
    main()
