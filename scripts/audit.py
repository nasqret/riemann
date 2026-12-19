#!/usr/bin/env python3
"""Check historical evidence offline. No networking, Lean execution or code from the archive."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[1]
EV = ROOT/'evidence'
MIT = EV/'mit'
MANIFEST = '245c3d994f61845f4d8e5f6d63ebf40158802018e5f16d6e161e6ff1eff06917'
PROOF = '109cd7c5fb240be5a017dd906062cdb8540353da2bcfa02401f4c846662bcd5b'
MATHLIB = 'b20642cb97508fc0be50896e2922bf1b780c74c966525cc1b079d1a1dc030fef'
A = 'compact-lake-comparator-paranoid-local.log'
B = 'compact-lake-comparator-paranoid-remote.log'
FILES = [A, B, 'compact-axioms.log', 'compact-modules.txt', 'compact-replay-leanchecker.results.txt',
         'compact-standalone-con-leche-compare.log','compact-standalone-con-ron-compare.log',
         'explicit-statements.lean','explicit-statements.out','exports.sha256']
ORDER = ['nanoda','Lean paranoid','lean4lean','nanoda','con-leche','con-ron','Lean default']
TARGETS = ['riemannHypothesis','riemannZeta_eq_zero_re','LFunction_ne_zero_of_half_lt_re',
           'LFunction_eq_zero_re','LFunction_eq_zero_re_of_isPrimitive']
AXIOMS = {'propext','Quot.sound','Classical.choice'}

def need(ok, what):
    if not ok:
        raise ValueError(what)

def digest(path):
    h = sha256()
    with path.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):
            h.update(b)
    return h.hexdigest()

def origin(name):
    return EV/'mit-compact.log' if name==B else MIT/name

def checksum_index():
    need(digest(MIT/'SHA256SUMS') == MANIFEST,'MIT checksum list changed')
    return {s[66:]:s[:64] for s in (MIT/'SHA256SUMS').read_text().splitlines()}

def logged_exit(s):
    need(re.findall(r'^\s*Exit status: (.*)$',s,re.M)==['0'],'missing or unsuccessful recorded exit')

def verdicts(s, archived=False):
    """Match the v4.35.0 output contract. An exit code is checked separately by the runner."""
    lines=s.splitlines()
    expected=[line for k in ORDER for line in ('Running '+k+' kernel on solution',k+' kernel accepts the solution')]
    got=[line for line in lines if line.endswith(' kernel on solution') or 'kernel accepts the solution' in line]
    need(got==expected,'unexpected checker identities, order or multiplicity')
    need('kernel rejected' not in s and 'kernel rejects' not in s and '--inadvisably-no-sandbox' not in s,
         'rejection or disabled sandbox')
    need(lines.count('Your solution is okay!')==1 and
         lines.index('Your solution is okay!')>lines.index(expected[-1]),'no unique final acceptance')
    for tool in ('con-leche','con-ron'):
        need(len(re.findall('^'+tool+r': accepted \d+ declarations \(--verified\)$',s,re.M))==1,
             'missing verified mode for '+tool)
    if archived:
        logged_exit(s)
        need('lake comparator --paranoid"' in s and 'lean4---v4.35.0/' in s,'wrong recorded invocation')
        need('checked 204580 declarations' in lines and s.count('accepted 204583 declarations (--verified)')==2,
             'unexpected declaration totals')
        exports=re.findall(r'^Exporting #\[(.*)\] from (\w+)$',s,re.M)
        need([m for _,m in exports]==['Challenge','Main'],'wrong export origins')
        need(exports[0][0]==exports[1][0] and exports[0][0].split(', ')[4:9]==TARGETS,'wrong targets')
        need(all('Challenge.lean' in line for line in lines if 'declaration uses ' in line and 'sorry' in line),
             'placeholder warning outside challenge')
    return {name:[i for i,line in enumerate(lines,1) if line==name+' kernel accepts the solution']
            for name in dict.fromkeys(ORDER)}

def check_axioms(s,targets=TARGETS):
    found=re.findall(r"^'([^']+)' depends on axioms: \[([^\]]*)\]$",s,re.M)
    need([t for t,_ in found]==targets,'printed theorem list differs')
    need(all(set(row.split(', '))==AXIOMS for _,row in found),'unexpected axiom list')

def inspect_evidence(folder=None):
    hashes=checksum_index()
    def source(name):
        return folder/name if folder else origin(name)
    for name in FILES:
        need(digest(source(name))==hashes[name],'SHA-256 mismatch for '+name)
    need(digest(EV/'compact/grh-compact.tar.gz')==PROOF,'compact tarball changed')
    need(digest(EV/'compact/RiemannZeta.lean')==MATHLIB,'Mathlib source changed')
    with tarfile.open(EV/'compact/grh-compact.tar.gz') as tar:
        prefix='grh-compact/src/'
        names=[p[len(prefix):-5].replace('/','.') for p in tar.getnames()
               if p.startswith(prefix) and p.endswith('.lean')]
        for item in ('src/Main.lean','src/Statements.lean','Challenge.lean','comparator.json'):
            need(tar.extractfile('grh-compact/'+item).read()==(EV/'compact'/Path(item).name).read_bytes(),
                 'different copy of '+item)
    cfg=json.loads((EV/'compact/comparator.json').read_text())
    need(cfg==dict(challenge_module='Challenge',solution_module='Main',theorem_names=TARGETS,
                   definition_names=[],permitted_axioms=['propext','Quot.sound','Classical.choice'],
                   enable_nanoda=True),'changed Comparator settings')
    modules=source('compact-modules.txt').read_text().splitlines()
    runs=source('compact-replay-leanchecker.results.txt').read_text().splitlines()
    need(len(names)==len(set(names))==len(modules)==len(runs)==794,'wrong module count')
    need(all(re.fullmatch(r'\S+ ok \d+(\.\d+)?',row) for row in runs),'failed or malformed replay record')
    need(set(names)==set(modules)=={r.split()[0] for r in runs},'module sets disagree')
    ax=source('compact-axioms.log').read_text()
    check_axioms(ax)
    logged_exit(ax)
    result={k:verdicts(source(k).read_text(),True) for k in (A,B)}
    for tool in ('con-leche','con-ron'):
        s=source('compact-standalone-'+tool+'-compare.log').read_text()
        logged_exit(s)
        need('accepted 52173 declarations, 5 axioms justified' in s and
             '(204583 declarations accepted) (--verified)' in s,tool+' totals differ')
        need(re.findall('^'+tool+r': theorem (\S+) justified by the solution$',s,re.M)==TARGETS,
             tool+' targets differ')
    return result

def self_test():
    original=origin(B).read_text()
    axioms=origin('compact-axioms.log').read_text()
    bad = [(verdicts,original.replace('Lean default kernel accepts','Lean default kernel rejects')),
           (verdicts,original.replace('con-ron kernel accepts','nanoda kernel accepts')),
           (verdicts,original.replace('(--verified)','(--trusted)')),
           (verdicts,original.replace('Your solution is okay!','')),
           (logged_exit,original.replace('Exit status: 0','Exit status: 1')),
           (check_axioms,axioms.replace('propext','sorryAx',1))]
    for test,changed in bad:
        try:
            test(changed)
        except ValueError:
            continue
        raise ValueError('tamper test missed by '+test.__name__)
    print('Six in-memory record mutations rejected. No kernel was exercised by these mutations.')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--receipts',type=Path,help='directory of independent downloads using MIT filenames')
    parser.add_argument('--self-test',action='store_true')
    parser.add_argument('--log',type=Path,help='check only the structure of a fresh v4.35.0 comparison log')
    parser.add_argument('--axioms',type=Path,help='check only the five published axiom reports')
    args=parser.parse_args()
    try:
        if args.log or args.axioms:
            if args.log:
                verdicts(args.log.read_text())
                print('Six configurations present. Verify the process exit and inputs separately.')
            if args.axioms:
                check_axioms(args.axioms.read_text())
                print('All five expected axiom lists match.')
        else:
            report=inspect_evidence(args.receipts)
            print('10 MIT file hashes match the pinned list. 794 unique module names match the source archive.')
            print('All five axiom lists and both separate challenge comparison records match.')
            for label,name in zip('AB',(A,B)):
                print('MIT '+label+':',json.dumps(report[name]),'recorded exit 0')
            if args.self_test:
                self_test()
            print('Records only. This command does not check the Lean proof or authenticate its publisher.')
    except (OSError,ValueError,KeyError,tarfile.TarError) as error:
        sys.exit('STOP: '+str(error))
