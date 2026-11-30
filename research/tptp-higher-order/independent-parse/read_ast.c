/* Emit the small TH0 fragment needed by the TPS archive entries as Lean terms.
   Syntactic grouping, binding and declaration roles come from TPTP's JJParser. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "Parsing.h"
#include "Examine.h"
#include "Signature.h"

static void unsupported(const char *kind, int tag) {
    fprintf(stderr, "Unsupported %s %d\n", kind, tag);
    exit(1);
}

static const char *infix(ConnectiveType op) {
    switch (op) {
        case conjunction: return " ∧ ";
        case disjunction: return " ∨ ";
        case equivalence: return " ↔ ";
        case implication: case maparrow: return " → ";
        case application: return " ";
        case equation: return " = ";
        case typecolon: return " : ";
        default: unsupported("binary connective", op); return NULL;
    }
}

static void expression(FORMULA f) {
    if (!f) { fputs("Missing formula\n", stderr); exit(1); }
    switch (f->Type) {
        case atom: {
            TERM t = f->FormulaUnion.Atom;
            char *s = GetSymbol(t);
            if (t->Arguments != NULL) unsupported("non-atomic term", t->Type);
            fputs(!strcmp(s, "$tType") ? "Type" : !strcmp(s, "$o") ? "Prop" :
                  !strcmp(s, "$i") ? "Individual" : s, stdout);
            break;
        }
        case quantified: {
            QuantifiedFormulaType q = f->FormulaUnion.QuantifiedFormula;
            const char *symbol;
            switch (q.Quantifier) {
                case universal: symbol = "∀"; break;
                case existential: symbol = "∃"; break;
                case lambda: symbol = "fun"; break;
                default: unsupported("binder", q.Quantifier); return;
            }
            printf("(%s (%s : ", symbol, GetSymbol(q.Variable)); expression(q.VariableType);
            fputs(q.Quantifier == lambda ? ") => " : "), ", stdout);
            expression(q.Formula); putchar(')'); break;
        }
        case binary: case type_declaration: {
            BinaryFormulaType b = f->FormulaUnion.BinaryFormula;
            putchar('('); expression(b.LHS); fputs(infix(b.Connective), stdout);
            expression(b.RHS); putchar(')'); break;
        }
        case unary: {
            UnaryFormulaType u = f->FormulaUnion.UnaryFormula;
            if (u.Connective != negation) unsupported("unary connective",u.Connective);
            fputs("(¬ ", stdout); expression(u.Formula); putchar(')'); break;
        }
        default: unsupported("formula type", f->Type);
    }
}

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    SIGNATURE s = NewSignatureWithTypes();
    LISTNODE files = ParseFileOfFormulae(argv[1], NULL, s, 0, NULL);
    if (!files) return 1;
    for (LISTNODE n = files; n; n = n->Next) {
        if (!LogicalAnnotatedFormula(n->AnnotatedFormula)) continue;
        switch (GetListNodeStatus(n)) {
            case type: fputs("type\t", stdout); break;
            case conjecture: fputs("goal\t", stdout); break;
            case definition: fputs("definition\t", stdout); break;
            default: unsupported("role", GetListNodeStatus(n));
        }
        expression(GetListNodeFormula(n)); putchar('\n');
    }
}
