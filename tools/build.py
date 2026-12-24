"""Package only the runtime mod, with reproducible metadata."""
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
mod = root / 'mod'
info = json.loads((mod / 'info.json').read_text(encoding='utf8'))
prefix = '{name}_{version}'.format(**info)
archive = root / 'dist' / (prefix + '.zip')


def build():
    archive.parent.mkdir(exist_ok=True)
    with ZipFile(archive, 'w') as z:
        for path in sorted(mod.rglob('*')):
            if path.is_file() and path.suffix in {'.cfg', '.lua', '.json', '.png', '.txt'}:
                z.writestr(ZipInfo(prefix + '/' + path.relative_to(mod).as_posix()),
                           path.read_bytes(), ZIP_DEFLATED, compresslevel=9)
    with ZipFile(archive) as z:
        assert z.testzip() is None
    print(archive, flush=True)


if __name__ == '__main__':
    build()
