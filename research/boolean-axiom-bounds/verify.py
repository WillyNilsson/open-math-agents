#!/usr/bin/env python3
"""Check operator matrices and characteristic-two Diamond Lemma certificates."""
from collections import Counter
from functools import lru_cache
from hashlib import sha256
from itertools import product
from pathlib import Path
import csv
import json

BASE = Path(__file__).resolve().parent

def require(value, message):
    if not value:
        raise ValueError(message)


def parse(expression):
    stack = []
    for symbol in reversed(expression):
        if symbol in 'OC':
            stack.append((symbol, stack.pop(), stack.pop()))
        elif symbol == 'N':
            stack.append((symbol, stack.pop()))
        else:
            require(symbol.islower() and symbol.isascii(), 'invalid variable')
            stack.append(symbol)
    require(len(stack) == 1, 'invalid prefix expression')
    return stack[0]


def evaluate(term, value, binary, unary):
    if isinstance(term, str):
        return value(term)
    if term[0] == 'N':
        return unary(evaluate(term[1], value, binary, unary))
    return binary(evaluate(term[1], value, binary, unary), evaluate(term[2], value, binary, unary))


def finite(model, term, variables, rhs):
    q = model['prime']
    require(q in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97), 'invalid prime')
    left, right, neg = model['matrices']
    d = len(neg)
    require(d > 0 and all(len(m) == d and all(len(r) == d and all(isinstance(x,int) and 0 <= x < q for x in r) for r in m) for m in (left, right, neg)), 'invalid matrices')
    def apply(matrix, v):
        return tuple(sum(a*b for a,b in zip(row,v)) % q for row in matrix)
    def binary(x, y):
        return tuple((a+b) % q for a,b in zip(apply(left,x), apply(right,y)))
    def unary(x):
        return apply(neg,x)
    # A term defines a linear map of the direct sum of all variable spaces.
    for name, i in product(variables, range(d)):
        def value(v):
            return tuple(int(v == name and j == i) for j in range(d))
        require(evaluate(term, value, binary, unary) == value(rhs), 'finite countermodel fails')


def parity(words):
    result = set()
    for word in words:
        if word in result:
            result.remove(word)
        else:
            result.add(word)
    return frozenset(result)


def symbolic(model, term, variables, rhs):
    order = model['operators']
    require(sorted(order) == list('ABU'), 'invalid operator assignment')
    rules = model['rules']
    for left, terms in rules.items():
        require(left and all(c in 'ABU' for c in left), 'invalid leading word')
        require(len(set(terms)) == len(terms), 'repeated term')
        for w in terms:
            require(all(c in 'ABU' for c in w) and (len(w),w) < (len(left),left), 'nondecreasing rule')
    @lru_cache(maxsize=None)
    def normal(word):
        for i in range(len(word)):
            for j in range(i + 1,len(word)+1):
                terms = rules.get(word[i:j])
                if terms is not None:
                    return parity(out for t in terms for out in normal(word[:i]+t+word[j:]))
        return frozenset([word])
    def rewrite_at(word, i, lhs):
        return parity(out for t in rules[lhs] for out in normal(word[:i]+t+word[i+len(lhs):]))
    # Check inclusions and proper prefix/suffix overlaps in both orders.
    for a, b in product(rules, repeat=2):
        for i in range(len(a)-len(b)+1):
            if a[i:i+len(b)] == b:
                require(rewrite_at(a,0,a)==rewrite_at(a,i,b), 'unresolved inclusion')
        for n in range(1,min(len(a),len(b))):
            if a[-n:] == b[:n]:
                word = a + b[n:]
                require(rewrite_at(word,0,a) == rewrite_at(word,len(a)-n,b), 'unresolved overlap')
    require(normal('') == frozenset(['']), 'unit failed to survive')
    def multiply(op, pol):
        return parity(out for w in pol for out in normal(op+w))
    def binary(x,y):
        return multiply(order[0],x) ^ multiply(order[1],y)
    def unary(x):
        return multiply(order[2],x)
    # Evaluate each variable coefficient on the unit of the regular module.
    for name in variables:
        def value(v):
            return frozenset(['']) if v == name else frozenset()
        require(evaluate(term, value, binary, unary) == value(rhs), 'symbolic coefficient fails')


def main():
    src = BASE / 'equational_survivors.tsv'
    require(sha256(src.read_bytes()).hexdigest() == '83d18b2ad8123dbc9ead9f405ebfe1d6b0dff21d2e8e141b55655fc87517d625', 'unexpected upstream catalogue')
    with src.open() as f:
        catalogue = {r['id']:r for r in csv.DictReader(f, delimiter='\t')}
    models = json.loads((BASE / 'certificates.json').read_text())
    counts = Counter()
    for identifier, model in models.items():
        row = catalogue[identifier]
        expr, rhs = row['polish'].split('=')
        variables = sorted({v for v in expr if v.islower()} | {rhs})
        require(len(row['polish']) == int(row['weight']), 'length mismatch')
        if model['type'] == 'finite':
            finite(model, parse(expr), variables, rhs)
        else:
            require(model['type'] == 'symbolic', 'unrecognized format')
            symbolic(model, parse(expr), variables, rhs)
        counts[(row['system'],row['weight'])] += 1
    headline = {r['id'] for r in catalogue.values() if r['system']=='EQ_ON' and r['weight']=='17'}
    require(len(headline)==12 and headline.issubset(models), 'incomplete length-17 coverage')
    for (signature,weight),count in sorted(counts.items()):
        print(f'{signature} length {weight}: {count} checked')
    print(f'{len(models)} countermodels checked; all 12 disjunction/negation survivors of length 17 excluded.')

if __name__ == '__main__':
    main()
