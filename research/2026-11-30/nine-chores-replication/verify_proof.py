"""Check the released nine-chore refutation directly against the verified EFX input."""
import argparse
import gzip
import json
from array import array
from fractions import Fraction
from functools import lru_cache
from math import lcm, prod
from pathlib import Path

from verify_input import require, verify_input

CAPTURE = Path("zero9_minimal_replay_capture1/capture")
ARITHMETIC = Path("zero9_selected_farkas_final1/arithmetic_certificates.jsonl")
TRACE = Path("zero9_rup_source_cache_run1/trimmed_trace.jsonl")


def records(path):
    if path.exists():
        stream = path.open("rb")
    else:
        stream = gzip.open(str(path) + ".gz", "rb")
    with stream:
        for line in stream:
            yield json.loads(line)


def compact_clause(literals):
    return array("h", literals).tobytes()


def read_atoms(directory, model):
    metadata = json.loads((directory / CAPTURE / "metadata.json").read_text())
    require(metadata["variables"] == model.variables and metadata["true_atom"] == 1,
            "Unexpected capture coordinates")
    basis = [model.primes[name] for name in model.variables] + [2]
    affine_codes, coefficients = {}, {}
    for entry in records(directory / CAPTURE / "atoms.jsonl"):
        index, vector = entry["id"], entry["affine_le_zero"]
        require(type(index) is int and 2 <= index < 32767 and index not in coefficients,
                "Duplicate or invalid atom identifier")
        require(len(vector) == len(basis) and all(type(a) is int for a in vector),
                "Invalid affine vector")
        numerator = prod(p**a for p, a in zip(basis, vector) if a > 0)
        denominator = prod(p**(-a) for p, a in zip(basis, vector) if a < 0)
        affine_codes[index] = Fraction(numerator, denominator)
        coefficients[index] = [(i, a) for i, a in enumerate(vector) if a]
    return affine_codes, coefficients


@lru_cache(maxsize=1024)
def weight(text):
    require(isinstance(text, str), "Weights must be exact rational strings")
    return Fraction(text)


def check_arithmetic(directory, coefficients, width):
    certified = set()
    for entry in records(directory / ARITHMETIC):
        clause = entry["clause"]
        terms = []
        for index, value in entry["weights"]:
            require(type(index) is int and 0 <= index < len(clause), "Invalid weight index")
            terms.append((clause[index], weight(value)))
        scale = lcm(*(w.denominator for _, w in terms))
        combined = [0] * width
        strict = False
        for literal, multiplier in terms:
            amount = multiplier.numerator * (scale // multiplier.denominator)
            require(amount >= 0, "Negative arithmetic multiplier")
            # To falsify literal +a one needs F_a > 0. Write this as
            # -F_a < 0. Falsifying literal -a instead requires F_a <= 0.
            if literal > 0:
                strict |= amount > 0
                amount = -amount
            for variable, coefficient in coefficients[abs(literal)]:
                combined[variable] += amount * coefficient
        require(not any(combined[:-1]), "A variable survived the weighted sum")
        constant = combined[-1]
        require(constant > 0 or (constant == 0 and strict), "No arithmetic contradiction")
        certified.add(compact_clause(clause))
    return certified


def reverse_unit_propagation(clause, reason_ids, known):
    # Each proposed clause follows if setting all of its literals false
    # forces an already proved clause to be false.
    true = {-v for v in clause}
    conflict = any(-v in true for v in true)
    for index in reason_ids:
        if conflict:
            raise ValueError("Reason supplied after contradiction")
        reason = known[index]
        unit = 0
        for literal in reason:
            if -literal not in true:
                if literal in true or unit:
                    raise ValueError("Reason is satisfied or has multiple unassigned literals")
                unit = literal
        if unit:
            true.add(unit)
        else:
            conflict = True
    require(conflict, "Propagation did not refute the negated clause")


def check_derivation(directory, affine_codes, admitted, certified):
    known = {}
    input_count = theory_count = derived_count = reason_count = 0
    contradicted = False
    for entry in records(directory / TRACE):
        identifier, clause = entry["id"], tuple(entry["clause"])
        require(type(identifier) is int and identifier > 0 and identifier not in known,
                "Duplicate or invalid clause identifier")
        require(all(type(lit) is int and (abs(lit) in affine_codes or abs(lit) == 1)
                    for lit in clause), "Unknown literal")
        if entry["kind"] == "axiom":
            if entry["source"] == "input":
                if clause != (1,):
                    require(all(lit < -1 for lit in clause), "Unexpected input literal")
                    forms = {affine_codes[-lit] for lit in clause}
                    require(tuple(sorted(forms)) in admitted, "Premise is absent from EFX input")
                input_count += 1
            else:
                require(entry["source"] == "theory" and compact_clause(clause) in certified,
                        "Unproved arithmetic premise")
                theory_count += 1
        else:
            require(entry["kind"] == "rup", "Unknown derivation rule")
            reverse_unit_propagation(clause, entry["reasons"], known)
            reason_count += len(entry["reasons"])
            derived_count += 1
        known[identifier] = clause
        contradicted |= not clause
    require(contradicted, "The trace never proved the empty clause")
    return dict(input_axioms=input_count, arithmetic_axioms=theory_count,
                derived_clauses=derived_count, propagation_reasons=reason_count)


def verify(repository):
    model = verify_input(repository)
    directory = repository / "continuation" / "exact_search"
    affine_codes, coefficients = read_atoms(directory, model)
    certified = check_arithmetic(directory, coefficients, len(model.variables) + 1)
    counts = check_derivation(directory, affine_codes, model.premises, certified)
    return dict(status="PASS", input=model.counts, proof=counts,
                distinct_certified_arithmetic_clauses=len(certified), empty_clause_derived=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("upstream_checkout", type=Path)
    print(json.dumps(verify(parser.parse_args().upstream_checkout), indent=2))
