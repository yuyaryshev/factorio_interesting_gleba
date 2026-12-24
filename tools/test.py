"""Run the packaged mod on Factorio 2.1.28 Debug in a private write-data directory."""
import json
import subprocess
import sys
from pathlib import Path
from shutil import copyfile
from build import root, archive, build

game = Path(r'G:\G\Factorio\Factorio_2.1.28_Debug')
exe = game / 'bin/x64/factorio.exe'
lab = root / '.lab'
if '--release' in sys.argv:
    lab = lab / 'release'
elif '--graphics' not in sys.argv:
    lab = lab / 'headless'
mods = lab / 'mods'
mods.mkdir(parents=True, exist_ok=True)
cfg = lab / 'config.ini'
cfg.write_text('[path]\nread-data=' + str(game / 'data') + '\nwrite-data=' + str(lab)
               + '\n[general]\nlocale=ru\n[other]\ncheck-updates=false\n', encoding='utf8')
build()
copyfile(archive, mods / archive.name)
names = ['base', 'quality', 'elevated-rails', 'space-age', 'interesting-gleba']
if '--release' not in sys.argv:
    names.append('ig-tests')
    test = mods / 'ig-tests_0.1.0'
    test.mkdir(exist_ok=True)
    for path in (root / 'tests').glob('*.*'):
        copyfile(path, test / path.name)
(mods / 'mod-list.json').write_text(json.dumps({'mods':[dict(name=n,enabled=True) for n in names]}))

def run(name,*args):
    log = lab / (name+'.log')
    with log.open('wb') as out:
        p = subprocess.run([exe, '--config', cfg, '--mod-directory', mods, *args],
                           cwd=lab, stdout=out, stderr=subprocess.STDOUT, timeout=480,
                           creationflags=subprocess.CREATE_NO_WINDOW)
    s = log.read_text(encoding='utf8',errors='replace')
    print('\n'.join(l for l in s.splitlines() if 'IG-' in l or 'Warning' in l or 'Factorio 2.' in l))
    if p.returncode or 'Error' in s:
        print(s[-2400:])
        sys.exit(1)
    return s

save=lab / 'gleba.zip'
seed = sys.argv[sys.argv.index('--seed')+1] if '--seed' in sys.argv else '314159'
run('create','--create',save,'--map-gen-seed',seed)
if 'ig-tests' not in names:
    s=run('release','--benchmark',save,'--benchmark-ticks','600','--benchmark-runs','1')
    assert 'ig-tests' not in s and '__interesting-gleba__/control.lua' in s and 'Performed 600 updates' in s
else:
    graphics = '--graphics' in sys.argv
    if graphics:
        s=run('graphics','--benchmark-graphics',save,'--benchmark-ticks','440','--window-size','1024x768','--cache-sprite-atlas')
    else:
        s=run('benchmark','--benchmark',save,'--benchmark-ticks','18900','--benchmark-runs','1')
    if ('IG-FIELD-PASS' if graphics else 'IG-PASS') not in s:
        print(s[-1000:])
        sys.exit(1)
