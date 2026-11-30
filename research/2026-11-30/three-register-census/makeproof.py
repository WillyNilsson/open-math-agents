"""Generate a Lean proof of the exact halting time of a listed register machine.

Usage: python makeproof.py CENSUS ROW OUTPUT --compiler PATH/TO/register/decider/utils.py
The generator is untrusted. Each circuit lemma checks its own instructions by
definitional reduction, then proves arbitrary repetition by induction.
"""
import argparse
import ast
from pathlib import Path

def trace(program):
    dim = 1 + max(int(op[0]) for op in program)
    counters = (0,) * dim
    pc = steps = pending_steps = 0
    origin = (pc, counters)
    records, history, shapes = [], [], {}
    def flush():
        nonlocal origin, pending_steps
        if pending_steps:
            records.append(('direct', origin, (pc, counters), pending_steps, None))
            origin = (pc, counters)
            pending_steps = 0
    while pc >= 0:
        if len(records) > 50000:
            raise ValueError("Certificate too long")
        w = program[pc]
        r = int(w[0])
        history.append((pc, counters))
        a = list(counters)
        sign = 1 if w[1] == '+' else (-1 if a[r] else 0)
        a[r] += sign
        dest = w[2] if sign else w[3]
        pc = ord(dest)-65 if dest != '*' else -1
        counters = tuple(a)
        steps += 1
        pending_steps += 1
        if pc < 0:
            break
        same = [j for j in range(len(history)-1, max(-1, len(history)-31), -1) if history[j][0] == pc]
        for j in same[:4]:
            first = history[j][1]
            delta = tuple(b-a for a,b in zip(first,counters))
            low = [0]*dim
            fixed = [None]*dim
            limits=[]
            for u, before in history[j:]:
                z = program[u]
                r = int(z[0])
                if z[1] == '+':
                    continue
                if before[r] == 0:
                    fixed[r] = first[r]
                    if delta[r] != 0:
                        limits.append(0)
                else:
                    low[r] = max(low[r], first[r]-before[r]+1)
                    if delta[r] < 0:
                        limits.append((before[r]-1)//(-delta[r]))
            if not limits:
                raise ValueError("Nonhalting trajectory")
            repeats = min(limits)
            if repeats == 0:
                continue
            length = len(history)-j
            key = (pc,length,delta,tuple(max(0,b-max(-d,0)) for b,d in zip(low,delta)),tuple(fixed))
            seq = shapes.setdefault(key,len(shapes))
            f = [counters[r]-max(-delta[r],0)*repeats-key[3][r] for r in range(dim) if fixed[r] is None]
            assert all(x>=0 for x in f)
            flush()
            counters = tuple(a+d*repeats for a,d in zip(counters,delta))
            records.append(('circuit',origin,(pc,counters),length*repeats,(seq,repeats,f)))
            origin = (pc,counters)
            steps += length*repeats
            history.clear()
            break
        if len(history)>48:
            del history[:15]
    flush()
    return dim, shapes, records, steps

def compile_fm(program,compiler_file):
    tree=ast.parse(compiler_file.read_text())
    tree.body=[t for t in tree.body if isinstance(t,ast.FunctionDef) and t.name in ('get_fractran_row','parse_line')]
    namespace={}
    exec(compile(tree,str(compiler_file),'exec'),namespace)
    return namespace['parse_line']('_'.join(program))

def write_proof(row, program, compiler):
    dim, shapes, records, steps = trace(program)
    compiled=compile_fm(program,compiler)
    n=len(program)
    assert all(len(t)==n+dim for t in compiled)
    def vec(xs):
        return '⟨'+', '.join(map(str,xs))+'⟩'
    def state(p,xs):
        return '(state'+str(p if p>=0 else 'H')+' '+' '.join('('+str(v)+')' for v in xs)+')'
    def names(pc):
        return ['x'+str(r) for r in range(dim)]
    src=['import BBfLean.FM','import Mathlib.Tactic.Convert','',f'/-! Census row {row}, one-based. Source program: {"_".join(program)}. -/','set_option linter.unnecessarySeqFocus false','set_option maxRecDepth 8192','set_option maxHeartbeats 2000000',f'namespace MBB9Row{row}','','abbrev Q := '+' × '.join(['ℕ']*(n+dim)),'def fm : Q → Option Q']
    ids=['a'+str(i) for i in range(n+dim)]
    for ins in compiled:
        left=vec([s+(f'+{-d}' if d<0 else '') for s,d in zip(ids,ins)])
        right=vec([s+(f'+{d}' if d>0 else '') for s,d in zip(ids,ins)])
        src.append(f'  | {left} => some {right}')
    src+=['  | _ => none','']
    for p in range(-1,n):
        tag=p if p>=0 else 'H'
        src.append(f'def state{tag} ({" ".join(names(p))} : ℕ) : Q := '+vec([int(i==p) for i in range(n)]+names(p)))
    src+=['','abbrev Moves (c : Q) (n : ℕ) (d : Q) := stepNat fm n c = some d','']
    def add(*terms):
        return '+'.join(str(x) for x in terms if x!=0) or '0'
    for (p,length,delta,offset,fixed),label in shapes.items():
        free=[names(p)[i] for i in range(dim) if fixed[i] is None]
        starts=[]; ends=[]; before=[]; between=[]
        args=[]
        for i,(d,b,fix) in enumerate(zip(delta,offset,fixed)):
            if fix is not None:
                assert d==0
                for l in [starts,ends,before,between]: l.append(fix)
                continue
            x=names(p)[i];dn=max(0,-d);up=max(0,d)
            shift_down=f'{dn}*k' if dn else 0
            shift_up=f'{up}*k' if up else 0
            starts.append(add(x,shift_down,b))
            ends.append(add(x,shift_up,b))
            before.append(add(x,shift_down,b,dn))
            between.append(add(x,up,shift_down,b))
            args.append('('+add(x,up)+')')
        src += [f'private theorem circuit{label} (k {" ".join(free)} : ℕ) :',
                f'    Moves {state(p,starts)} ({length}*k) {state(p,ends)} := by',
                '  induction k'+(' generalizing '+' '.join(free) if free else '')+' with',
                '  | zero => simp only [Nat.mul_zero, Nat.add_zero] <;> rfl',
                '  | succ k ih =>',
                f'    have one : Moves {state(p,before)} {length} {state(p,between)} := by rfl',
                f'    have h := stepNat_trans {length} ({length}*k) one (ih {" ".join(args)})',
                '    convert h using 1 <;> first | omega | (congr 1 <;> omega)','']
    def st(s):
        return state(s[0],s[1])
    # Isolate small pieces of the certificate so elaboration scales.
    blocks=[]
    for ix in range(0,len(records),18):
        batch=records[ix:ix+18]
        duration=sum(r[3] for r in batch)
        lab=f'block{len(blocks)}'
        blocks.append((lab,duration))
        src.append(f'private theorem {lab} : Moves {st(batch[0][1])} {duration} {st(batch[-1][2])} := by')
        dur=duration
        for typ,c,d,t,data in batch:
            if typ=='direct':
                h=f'(show Moves {st(c)} {t} {st(d)} by rfl)'
            else:
                j,k,vs=data
                h=f'(circuit{j} {k} '+' '.join(map(str,vs))+')'
            dur-=t
            if dur:
                src.append(f'  apply stepNat_trans {t} {dur} {h}')
            else:
                src.append(f'  exact {h}')
        src.append('')
    src.append(f'theorem exact_halting_time : haltsIn fm {st(records[0][1])} {steps} := by')
    t=steps
    for lab,dur in blocks:
        t-=dur
        src.append(f'  apply stepNat_haltsIn_add {t} {dur} {lab}')
    src+=['  exact ⟨_, rfl, rfl⟩','','#print axioms exact_halting_time',f'end MBB9Row{row}','']
    return '\n'.join(src), (len(shapes),len(records),steps)

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('census',type=Path)
    p.add_argument('row',type=int)
    p.add_argument('output',type=Path)
    p.add_argument('--compiler',type=Path,required=True)
    args=p.parse_args()
    program=args.census.read_text().splitlines()[args.row-1].strip().split('_')
    proof, details=write_proof(args.row,program,args.compiler)
    args.output.write_text(proof)
    print(args.row,*details)
