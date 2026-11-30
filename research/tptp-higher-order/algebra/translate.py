"""Translate the TH0 fragment used by the seven original inputs to Lean.

Each declared type and constant becomes a parameter of the translated conjecture. Every definition
becomes its original equation as a hypothesis. The conjecture is the conclusion.
Unknown syntax, free unrecognized roles, or unconsumed tokens stop the translation.
"""
import re
from pathlib import Path
ROOT = Path(__file__).resolve().parent
TOKEN = re.compile(r'\s+|<=>|!=|=>|[!^?@><=&|~:,().\[\]]|\$?[A-Za-z_][A-Za-z_0-9]*')
precedence = {'<=>':0, '!=':4, '=>': 1, '>': 1, '|': 2, '&': 3, '=': 4, '@': 5}
leanop = {'<=>':'↔', '!=':'≠', '=>': '→', '>': '→', '|':'∨', '&':'∧', '=':'='}
basic = {'$o':'Prop', '$i':'Individual', '$tType':'Type'}

class Parser:
    def __init__(self, source):
        source = re.sub(r'%[^\n]*','',source)
        self.tokens = []
        while source:
            match = TOKEN.match(source)
            if not match:
                raise ValueError(f'Unknown token {source[:20]}')
            source = source[match.end():]
            if not match.group().isspace():
                self.tokens.append(match.group())
        self.pos = 0
    def take(self, expected=None):
        value = self.tokens[self.pos]
        if expected is not None and value != expected:
            raise ValueError(f'Expected {expected}, got {value} at token {self.pos}')
        self.pos += 1
        return value
    def peek(self):
        return self.tokens[self.pos]
    def expr(self, minimum=0):
        value = self.take()
        if value == '(':
            value = self.expr()
            self.take(')')
        elif value in ('!', '?', '^'):
            binder = value
            self.take('[')
            binders = []
            while True:
                name = self.take()
                self.take(':')
                binders.append(f'({name} : {self.expr()})')
                if self.peek() == ']':
                    break
                self.take(',')
            self.take(']')
            self.take(':')
            # THF quantifiers bind a unitary formula: a parenthesized expression
            # or another unitary formula. A connective outside it remains outside.
            body = self.expr(6)
            value = body
            for item in reversed(binders):
                if binder == '^':
                    value = f'(fun {item} => {value})'
                else:
                    symbol = '∀' if binder == '!' else '∃'
                    value = f'({symbol} {item}, {value})'
        elif value == '~':
            value = f'(¬ {self.expr(6)})'
        else:
            if not re.fullmatch(r'\$?[a-zA-Z_][a-zA-Z0-9_]*', value):
                raise ValueError(f'Unexpected atom {value}')
            value = basic.get(value,value)
        while self.peek() in precedence and precedence[self.peek()] >= minimum:
            op = self.take()
            right = self.expr(precedence[op]+(1 if op in ('@','=','!=') else 0))
            value = f'({value} {right})' if op == '@' else f'({value} {leanop[op]} {right})'
        return value
    def input(self):
        declarations, definitions, goals = [], [], []
        while self.pos < len(self.tokens):
            self.take('thf'); self.take('(')
            self.take(); self.take(',')
            role = self.take(); self.take(',')
            if role == 'type':
                symbol = self.take(); self.take(':')
                declarations.append(f'({symbol} : {self.expr()})')
            elif role == 'definition':
                definitions.append(self.expr())
            elif role == 'conjecture':
                goals.append(self.expr())
            else:
                raise ValueError(f'Unexpected role {role}')
            self.take(')'); self.take('.')
        if len(goals) != 1:
            raise ValueError('Expected one conjecture')
        if '$i' in self.tokens:
            declarations.insert(0, '(Individual : Type)')
        return declarations, definitions, goals[0]

def generate():
    out = ["-- Generated from the bundled archive inputs by translate.py.", "set_option autoImplicit false", "namespace TPS", ""]
    for source in sorted((ROOT / 'Problems').glob('*.p')):
        name = source.stem.replace('^', '_')
        params, definitions, formula = Parser(source.read_text()).input()
        if definitions:
            raise ValueError('Unexpected definitions in these inputs')
        ordered = ['a','cZ','cP','cL','cR','t']
        params.sort(key=lambda p: ordered.index(p[1:].split()[0]))
        out += [f'def {name} ' + ' '.join(params) + ' : Prop :=', '  ' + formula, '']
    return chr(10).join(out + ['end TPS', ''])

if __name__ == '__main__':
    (ROOT / 'Exact.lean').write_text(generate())
