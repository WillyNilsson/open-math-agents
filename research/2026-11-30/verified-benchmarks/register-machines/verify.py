"""Audit the pinned MBB(9) list, replay every two-register survivor, and emit Lean proofs."""
import argparse
import csv
import hashlib
import io
from pathlib import Path
import re
import zipfile

CENSUS_SHA256 = "b3e1cc8f70b14eae78781a830303f41aba4720d7ebbe8e5417936feba466deae"
EARLIER_ZIP_SHA256 = "52b1569d28d307724351a81cc76f6bb663380d73f9c61970a030c64e8f7d9e07"
LIMIT = 124686


def two_register_rows(data):
    for row, program in enumerate(data.decode().splitlines(), 1):
        instructions = program.split("_")
        assert len(instructions) <= 9
        if all(instruction[0] in "01" for instruction in instructions):
            yield row, program


def execute(program):
    """Literal INC and DEC semantics. Each instruction, including a jump to *, costs one."""
    instructions = program.split("_")
    registers = [0, 0]
    pc = "A"
    checkpoints = [(0, pc, tuple(registers))]
    peak = 0
    for steps in range(1, LIMIT + 1):
        instr = instructions[ord(pc) - ord("A")]
        reg = int(instr[0])
        if instr[1] == "+":
            registers[reg] += 1
            pc = instr[2]
        elif instr[1] == "-" and registers[reg] > 0:
            registers[reg] -= 1
            pc = instr[2]
        else:
            assert instr[1] == "-"
            pc = instr[3]
        peak = max(peak, *registers)
        if steps % 256 == 0 or pc == "*":
            checkpoints.append((steps, pc, tuple(registers)))
        if pc == "*":
            return checkpoints, peak
    raise AssertionError(f"Unresolved within the claimed bound: {program}")


def lean_tuple(values):
    return "⟨" + ",".join(map(str, values)) + "⟩"


def encode_config(config):
    _, pc, registers = config
    return lean_tuple([int(pc == label) for label in "ABCDEFGHI"] + list(registers))


def compiled_vectors(program):
    """Upstream encoding for the programs checked here, all without self-targets."""
    instructions = program.split("_")
    registers = sorted({int(instruction[0]) for instruction in instructions})
    assert registers == list(range(len(registers)))
    width = len(instructions) + len(registers)
    vectors = []
    for label, instruction in zip("ABCDEFGHI", instructions, strict=True):
        reg = int(instruction[0])
        for index, target in enumerate(instruction[2:]):
            assert target != label
            row = [0] * width
            row[ord(label) - ord("A")] = -1
            if target != "*":
                row[ord(target) - ord("A")] = 1
            if instruction[1] == "+":
                row[9 + reg] = 1
            elif index == 0:
                row[9 + reg] = -1
            vectors.append(row)
    return vectors


def check_formal_programs(raw):
    """Check the actual Lean transition clauses against their source census rows."""
    source_files = {3317: "Nonhalt3317.lean", 6718: "MBB9TwoRegisters.lean",
                    7098: "MBB9Row7098.lean", 7298: "Nonhalt7298.lean"}
    programs = raw.decode().splitlines()
    for number, filename in source_files.items():
        vectors = compiled_vectors(programs[number-1])
        lean = Path(__file__).with_name(filename).read_text()
        transition = lean.split("def fm :", 1)[1].split("| _ => none", 1)
        assert len(transition) == 2
        clauses = re.findall(r"\| ⟨([^⟩]+)⟩ => some ⟨([^⟩]+)⟩", transition[0])
        assert len(clauses) == len(vectors)
        for vector, (left, right) in zip(vectors, clauses, strict=True):
            names = "abcdefghijklm"[:len(vector)]
            for variables, sign in [(left, -1), (right, 1)]:
                expected = [name + (f"+{k*sign}" if k*sign > 0 else "")
                            for name, k in zip(names, vector, strict=True)]
                assert [term.strip() for term in variables.split(",")] == expected


def lean_proof(number, program, checkpoints):
    """Each 256-instruction block is proved by kernel reduction. Composition is balanced."""
    header = [
        "import BBfLean.FM", "set_option maxRecDepth 10000",
        "set_option maxHeartbeats 3000000", f"namespace R{number}", f"-- {program}",
        "abbrev Q := " + " × ".join(["ℕ"] * 11), "def fm : Q → Option Q",
    ]
    for row in compiled_vectors(program):
        lhs = [c + (f"+{-k}" if k < 0 else "") for c, k in zip("abcdefghijk", row)]
        rhs = [c + (f"+{k}" if k > 0 else "") for c, k in zip("abcdefghijk", row)]
        header.append(f"  | {lean_tuple(lhs)} => some {lean_tuple(rhs)}")
    header.append("  | _ => none")
    for i in range(1, len(checkpoints)):
        left, right = checkpoints[i - 1:i + 1]
        header.append(f"private theorem block{i} : stepNat fm {right[0]-left[0]} "
                      f"{encode_config(left)} = some {encode_config(right)} := by rfl")

    def compose(lo, hi):
        if lo + 1 == hi:
            return f"block{hi}"
        mid = (lo + hi) // 2
        a, b = compose(lo, mid), compose(mid, hi)
        start, stop = checkpoints[lo], checkpoints[hi]
        name = f"span{lo}_{hi}"
        header.append(f"private theorem {name} : stepNat fm {stop[0]-start[0]} "
                      f"{encode_config(start)} = some {encode_config(stop)} :=\n"
                      f"  stepNat_trans {checkpoints[mid][0]-start[0]} {stop[0]-checkpoints[mid][0]} {a} {b}")
        return name
    last = checkpoints[-1]
    full_trace = compose(0, len(checkpoints) - 1)
    header.extend([f"theorem runtime : haltsIn fm {encode_config(checkpoints[0])} {last[0]} := "
                   f"⟨_, {full_trace}, rfl⟩", "#print axioms runtime", f"end R{number}"])
    return "\n".join(header) + "\n"


def audit(census, earlier, output):
    raw = census.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == CENSUS_SHA256
    assert len(raw.splitlines()) == 18768
    check_formal_programs(raw)
    selected = list(two_register_rows(raw))
    assert len(selected) == 17
    if earlier:
        source = earlier.read_bytes()
        assert hashlib.sha256(source).hexdigest() == EARLIER_ZIP_SHA256
        with zipfile.ZipFile(io.BytesIO(source)) as archive:
            pre = archive.read("sz9_247899.txt")
        assert len(pre.splitlines()) == 247899
        assert {p for _,p in two_register_rows(pre)} == {p for _,p in selected}
    if output:
        output.mkdir(parents=True, exist_ok=True)
    results = []
    for number, program in selected:
        points, peak = execute(program)
        steps, pc, (a,b) = points[-1]
        assert pc == "*"
        results.append((number, program, steps, a, b, peak))
        if output:
            (output / f"Row{number}.lean").write_text(lean_proof(number, program, points))
    assert max(row[2] for row in results) == 124686
    assert max(max(row[3:5]) for row in results) == 37957
    assert max(row[5] for row in results) == 37957
    return results


if __name__ == "__main__":
    import sys
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("census", type=Path)
    parser.add_argument("--earlier-zip", type=Path)
    parser.add_argument("--emit-lean", type=Path)
    args = parser.parse_args()
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("row","program","steps","register_0","register_1","largest_during_run"))
    writer.writerows(audit(args.census, args.earlier_zip, args.emit_lean))
