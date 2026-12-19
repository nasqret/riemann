"""Generate the offline code views, audit manifest and reproducible local ZIP."""
import hashlib
import audit
import json
import shlex
import os
from pathlib import Path
import zipfile
import tarfile

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)

def digest(path):
    with open(path, 'rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

# Render only after checking both original records against the pinned MIT list.
rows = audit.inspect_evidence()
# The displayed corollary must be the full declaration from the standalone file.
excerpt = Path('kernels.html').read_text().split('<code id="loebExcerpt">', 1)[1].split('</code>', 1)[0]
corollary = Path('checks/Loeb.lean').read_text().split('theorem noSelfConsistency', 1)[1].split('#print Theory', 1)[0]
if excerpt != 'theorem noSelfConsistency' + corollary.rstrip():
    raise ValueError('The Löb corollary differs from the standalone Lean file')
# The manual reproduction command must preserve the order of every exported root.
command = Path('kernels.html').read_text().split('set -- Quot',1)[1].split('lake env leanexport',1)[0]
roots = shlex.split(('Quot'+command).replace(chr(92)+chr(10), ' '))
for record in (audit.A,audit.B):
    for line in audit.origin(record).read_text().splitlines():
        if line.startswith('Exporting #[') and line.split('#[')[1].split(']')[0].split(', ') != roots:
            raise ValueError('Export roots in guide differ from '+record)
checks = [[name, rows[audit.B][name], name+' kernel accepts the solution']
          for name in ['Lean default','Lean paranoid','nanoda','lean4lean','con-leche','con-ron']]
records = []
for name in ['SHA256SUMS',*audit.FILES]:
    path = audit.origin(name)
    records.append(dict(name=name, local=path.relative_to(ROOT).as_posix(), sha=digest(path),
                        url='https://math.mit.edu/~drew/shortgrh/'+name))
for name in ['grh-compact.tar.gz','RiemannZeta.lean']:
    path = 'evidence/compact/'+name
    records.append(dict(name=name,local=path,sha=digest(path)))
guide = dict(rows=[dict(name=k,a=v,b=rows[audit.B][k]) for k,v in rows[audit.A].items()],
             records=records)
Path('site/records.js').write_text('// Generated from pinned receipts by scripts/build.py\n'
                                    'const guide = '+json.dumps(guide, indent=2)+';\n')
with tarfile.open('evidence/compact/grh-compact.tar.gz') as proof:
    modules = [p for p in proof.getnames() if p.startswith('grh-compact/src/') and p.endswith('.lean')]
    if len(modules) != 794:
        raise ValueError('Unexpected proof module count')
    for member in ['src/Main.lean','src/Statements.lean','Challenge.lean','comparator.json','LICENSE','NOTICE','ATTRIBUTION.md']:
        if proof.extractfile('grh-compact/'+member).read() != (Path('evidence/compact')/Path(member).name).read_bytes():
            raise ValueError('Upstream file differs from archive: '+member)
if digest('evidence/compact/RiemannZeta.lean') != 'b20642cb97508fc0be50896e2922bf1b780c74c966525cc1b079d1a1dc030fef':
    raise ValueError('Mathlib source changed')
sources = {path:Path(path).read_text() for path in
           ['RiemannHypothesis.lean','FromSeries.lean','checks/Equivalence.lean',
            'evidence/compact/Main.lean','evidence/compact/RiemannZeta.lean']}
payload = dict(sources=sources, checks=checks)
Path('site/source.js').write_text('// Generated from Lean and the pinned MIT log by scripts/build.py\n'
                                  'const audit = '+json.dumps(payload,ensure_ascii=False)+';\n')

files = [p for folder in ('site','evidence','scripts','checks','reference')
         for p in Path(folder).rglob('*') if p.is_file() and
         not any(s.startswith('.') and s != '.gitignore' for s in p.parts)
         and p.suffix not in ['.pyc','.olean','.ilean'] and '__pycache__' not in p.parts]
files.extend(p for p in Path('.').iterdir() if p.is_file() and
             (p.suffix in ['.lean','.md','.html','.sh','.py'] or p.name in ['lean-toolchain','.gitignore']))
files.sort()
manifest = Path('SHA256SUMS')
manifest.write_text(''.join(f'{digest(p)}  {p.as_posix()}\n' for p in files))
Path('downloads').mkdir(exist_ok=True)
target = Path('downloads/riemann.zip')
with zipfile.ZipFile(target,'w') as archive:
    for p in [*files,manifest]:
        meta = zipfile.ZipInfo('riemann/'+p.as_posix(), (2026,12,19,0,0,0))
        meta.create_system = 3
        meta.external_attr = (0o100755 if p.suffix == '.sh' else 0o100644) << 16
        archive.writestr(meta,p.read_bytes(),zipfile.ZIP_DEFLATED,compresslevel=6)
print(f'{len(files)} files in manifest, {target.stat().st_size:,} bytes in archive')
print(digest(target),target)
