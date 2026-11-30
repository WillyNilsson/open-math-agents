"""Test a table of menu probabilities using the published 498 inequalities.

Use a JSON object with the 160 keys in cyclic_five.json ("012:20" means
2 best and 0 worst on menu {0,1,2}). Use strings for noninteger values.
Prints a diagnostic and exits with code 1 for tables outside the model.
"""
import json
import sys
from fractions import Fraction as F
from pathlib import Path

def test(table):
    specification = json.loads(Path(__file__).with_name('cyclic_five.json').read_text())
    keys = specification['keys']
    if set(table)!=set(keys):
        return 'The input must have exactly the 160 listed cell keys.'
    try:
        cells = {k:F(str(v)) for k,v in table.items()}
    except (ValueError,ZeroDivisionError):
        return 'Each cell must contain a rational number.'
    measurement = [F(1)] + [cells[k] for k in specification['coordinates'][1:]]
    for key, coefficients in zip(keys,specification['reconstruction']):
        predicted = sum(F(v)*x for v,x in zip(coefficients,measurement))
        if predicted != cells[key]:
            return f'{key} fails an affine equality of the cyclic model.'
    for index,row in enumerate(specification['facets'],start=1):
        slack = sum(v*x for v,x in zip(row,measurement))
        if slack<0:
            return f'Facet {index} is violated with slack {slack}.'
    return None

if __name__ == '__main__':
    if len(sys.argv)!=2:
        sys.exit('Usage: python test_cyclic_data.py table.json')
    result = test(json.loads(Path(sys.argv[1]).read_text()))
    if result:
        print(result)
        sys.exit(1)
    print('The table belongs to the cyclically invariant five-option random ranking model.')
