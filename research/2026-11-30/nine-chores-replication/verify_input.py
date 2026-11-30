"""Check the formal input against the definition of three-agent, nine-chore EFX."""
import argparse
import hashlib
import itertools
import json
import re
from collections import Counter
from dataclasses import dataclass
from fractions import Fraction
from math import prod
from pathlib import Path

EXPECTED_INPUT = "65b0e3d6b2f234a6391db058771b8597a7bdd6feb003813ddc88630843ceab5b"
INPUT_PATH = Path("continuation/exact_search/zero_minimum9_reference_strict.smt2")


def require(condition, message):
    if not condition:
        raise ValueError(message)


@dataclass
class VerifiedInput:
    variables: list
    primes: dict
    premises: set
    counts: dict


def canonical_coordinates():
    # Map formal sums to products of distinct primes. Unique factorization
    # identifies every coefficient exactly. The prime 2 represents constant 1.
    available = iter([3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37,
                      41, 43, 47, 53, 59, 61, 67, 71, 73, 79])
    variables = []
    primes = {"0.0": 1, "1.0": 2}
    costs = [[], [], []]
    reference_chores = (1, 0, 0)
    for agent, row in enumerate(costs):
        for chore in range(9):
            if chore == agent:
                value = 1
            elif chore == reference_chores[agent]:
                value = 2
            else:
                name = f"c_{agent}_{chore}"
                value = next(available)
                primes[name] = value
                variables.append(name)
            row.append(value)
    return variables, primes, costs


def parse_expression(text):
    parents = []
    current = []
    for token in re.findall(r"\(|\)|[^\s()]+", text):
        if token == "(":
            parents.append(current)
            current = []
        elif token == ")":
            group = current
            current = parents.pop()
            current.append(group)
        else:
            current.append(token)
    require(not parents and len(current) == 1, "Incomplete SMT expression")
    return current[0]


def evaluate(node, environment):
    if isinstance(node, str):
        return environment[node]
    operator, *arguments = node
    if operator == "let":
        assignments, body = arguments
        local = {key: evaluate(value, environment) for key, value in assignments}
        require(len(assignments) == len(local), "Duplicate variable in SMT let")
        return evaluate(body, environment | local)
    if operator == "or":
        return tuple(sorted({evaluate(a, environment) for a in arguments}))
    if operator == "+":
        return prod(evaluate(a, environment) for a in arguments)
    left, right = [evaluate(a, environment) for a in arguments]
    if operator == ">":
        return Fraction(left, right)
    require(operator == "<", f"Unsupported operator {operator}")
    return Fraction(right, left)


def read_constraints(path, variables, primes):
    clauses, domain, declared = Counter(), Counter(), set()
    depth = 0
    pending = []
    for line in path.read_text().splitlines():
        line = line.partition(";")[0].strip()
        if not line:
            continue
        pending.append(line)
        depth += line.count("(") - line.count(")")
        if depth:
            continue
        command, *arguments = parse_expression(" ".join(pending))
        pending.clear()
        if command == "assert":
            value = evaluate(arguments[0], primes)
            if isinstance(value, tuple):
                clauses[value] += 1
            else:
                domain[value] += 1
        elif command == "declare-fun":
            name, parameters, result_type = arguments
            require(name not in declared and (parameters, result_type) == ([], "Real"),
                    "Unexpected variable declaration")
            declared.add(name)
        else:
            require([command, *arguments] in (["set-logic", "QF_LRA"], ["check-sat"]),
                    f"Unsupported command {command}")
    require(not pending and depth == 0 and set(variables) == declared,
            "Source declarations or final expression differ from the canonical domain")
    return clauses, domain


def expected_domain(variables, primes, costs):
    requirements = Counter(Fraction(primes[name]) for name in variables)
    requirements[Fraction(costs[0][2], costs[0][1])] += 1
    for chore in range(3, 8):
        requirements[Fraction(costs[0][chore], costs[0][chore + 1])] += 1
    return requirements


def possible_deletions(costs):
    # A candidate can be cheapest within a subset precisely when none of
    # its strict predecessors under the canonical constraints belong to it.
    order = [{(i, g) for g in range(9) if i != g} for i in range(3)]
    order[0].add((1, 2))
    order[0].update((g + 1, g) for g in range(3, 8))
    for edges in order:
        for vertex in range(9):
            edges.update({(a, b) for a, c in edges for d, b in edges
                          if c == vertex == d})
    totals, residuals = [], []
    for agent, row in enumerate(costs):
        total, residual = {}, {}
        for mask in range(512):
            group = [g for g in range(9) if mask & (1 << g)]
            total[mask] = prod(row[g] for g in group)
            eligible = [g for g in group if all((h, g) not in order[agent] for h in group)]
            residual[mask] = [total[mask] // row[g] for g in eligible] if len(group) > 1 else []
        totals.append(total)
        residuals.append(residual)
    return totals, residuals


def simplify_premises(clauses, domain):
    # Pure constants have no prime factors except 2. A positive constant in
    # a strict inequality makes its whole disjunction true. Other constant
    # literals can be removed.
    normalized = set()
    for forms in itertools.chain(clauses, ((form,) for form in domain)):
        constants = {f for f in forms if f.numerator.bit_count() == f.denominator.bit_count() == 1}
        if not any(f > 1 for f in constants):
            normalized.add(tuple(sorted(set(forms) - constants)))
    return normalized


def verify_input(repository):
    path = repository / INPUT_PATH
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    require(digest == EXPECTED_INPUT, "The input differs from the pinned release")
    variables, primes, costs = canonical_coordinates()
    clauses, domain = read_constraints(path, variables, primes)
    require(domain == expected_domain(variables, primes, costs), "Domain mismatch")
    premises = simplify_premises(clauses, domain)
    totals, residuals = possible_deletions(costs)
    complete = empty = literal_count = 0
    for owners in itertools.product(range(3), repeat=9):
        bundles = [0, 0, 0]
        for chore, agent in enumerate(owners):
            bundles[agent] |= 1 << chore
        if not all(bundles):
            empty += 1
            continue
        failures = [
            Fraction(trimmed, totals[i][other])
            for i, own in enumerate(bundles)
            for j, other in enumerate(bundles) if i != j
            for trimmed in residuals[i][own]
        ]
        clause = tuple(sorted(set(failures)))
        require(clauses[clause] > 0, f"Missing allocation clause for {owners}")
        clauses[clause] -= 1
        complete += 1
        literal_count += len(failures)
    require(not any(clauses.values()), "Extra allocation clauses")
    counts = dict(input_sha256=digest, variables=len(variables), domain_assertions=sum(domain.values()),
                  surjective_clauses=complete, empty_bundle_assignments=empty,
                  retained_deletion_literals=literal_count)
    return VerifiedInput(variables, primes, premises, counts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("upstream_checkout", type=Path)
    print(json.dumps(verify_input(parser.parse_args().upstream_checkout).counts, indent=2))
