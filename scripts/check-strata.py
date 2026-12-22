"""Check that the strata in the saved extract query follow the stated rule.

Rule: the area-quarter combinations with Fiji longline effort of at least
500,000 hooks in every year from 2000 to the last data year. The query lists
them by name; this check applies the rule to the public source and requires
the same list for each data end year the example uses.
"""
import importlib.util
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MIN_HOOKS = 500_000
FIRST_YEAR = 2000
LAST_YEARS = (2021, 2022)


def load_import_module():
    spec = importlib.util.spec_from_file_location('import_public', ROOT / 'scripts/import-public-data.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def query_strata():
    sql = (ROOT / 'workflow/extract-public.sql').read_text()
    listed = re.search(r'stratum IN \(([^)]*)\)', sql)
    if not listed:
        raise SystemExit('The extract query no longer lists its strata.')
    return sorted(re.findall(r"'([^']+)'", listed.group(1)))


def rule_strata(rows, last_year):
    hooks = defaultdict(float)
    for row in rows:
        year = int(row['YY'])
        if (FIRST_YEAR <= year <= last_year and row['flag_code'].strip() == 'FJ'
                and row['LAT5'].endswith('S') and int(row['LAT5'][:-1]) > 0):
            stratum = row['LAT5'] + '_' + row['LON5'] + '_Q' + row['QTR']
            hooks[stratum, year] += float(row['HHOOKS']) * 100
    strata = {stratum for stratum, _ in hooks}
    return sorted(s for s in strata
                  if all(hooks.get((s, year), 0) >= MIN_HOOKS for year in range(FIRST_YEAR, last_year + 1)))


def main():
    module = load_import_module()
    rows, _ = module.read_source(ROOT / 'data/public', module.SOURCES[0])
    listed = query_strata()
    for last_year in LAST_YEARS:
        chosen = rule_strata(rows, last_year)
        if chosen != listed:
            raise SystemExit(f'Strata rule to {last_year} gives {chosen}; the query lists {listed}.')
    print(f'PASS: the {len(listed)} strata in the extract query follow the rule '
          f'(at least {MIN_HOOKS:,} hooks in every year from {FIRST_YEAR}) for data to {", ".join(map(str, LAST_YEARS))}.')


if __name__ == '__main__':
    main()
