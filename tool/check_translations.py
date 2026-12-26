#!/usr/bin/env python3
"""Fails when any app_*.arb is missing or carrying extra keys vs app_en.arb.

gen-l10n only prints untranslated messages as a warning the CI never sees;
this keeps the door shut instead. Pass --check-unused to also report ARB keys
that are not referenced anywhere under lib/ (excluding lib/l10n/).
"""
import json
import re
import sys
from pathlib import Path


def keys(path: Path) -> set[str]:
    data = json.loads(path.read_text(encoding='utf-8'))
    # Both the '@key' descriptions of the template and the '@@locale' stamp
    # are metadata, not messages.
    return {k for k in data if not k.startswith('@')}


def find_unused_keys(root: Path, template_keys: set[str]) -> list[str]:
    lib_dir = root / 'lib'
    l10n_dir = lib_dir / 'l10n'
    sources: list[str] = []
    for dart_file in lib_dir.rglob('*.dart'):
        if l10n_dir in dart_file.parents:
            continue
        sources.append(dart_file.read_text(encoding='utf-8', errors='ignore'))
    corpus = '\n'.join(sources)
    unused: list[str] = []
    for key in sorted(template_keys):
        if not re.search(rf'(?:\.|["\']){re.escape(key)}\b', corpus):
            unused.append(key)
    return unused


def main() -> None:
    check_unused = '--check-unused' in sys.argv[1:]
    root = Path(__file__).resolve().parents[1]
    arb_dir = root / 'lib' / 'l10n'
    template = keys(arb_dir / 'app_en.arb')
    failed = False
    for path in sorted(arb_dir.glob('app_*.arb')):
        if path.name == 'app_en.arb':
            continue
        other = keys(path)
        for key in sorted(template - other):
            print(f'{path.name}: missing "{key}"')
            failed = True
        for key in sorted(other - template):
            print(f'{path.name}: extra "{key}"')
            failed = True
    if failed:
        sys.exit(1)
    print(f'translations complete ({len(template)} keys per language)')
    if check_unused:
        unused = find_unused_keys(root, template)
        if unused:
            print(f'unused keys ({len(unused)}):')
            for key in unused:
                print(f'  - {key}')
        else:
            print('no unused translation keys found')


if __name__ == '__main__':
    main()
