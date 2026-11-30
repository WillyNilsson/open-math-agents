"""Check the named source, conjecture, symbols, parents and each native THF proof step."""
import re
from pathlib import Path
from translate import Parser
ROOT=Path(__file__).resolve().parent

def split_top(text, delimiter):
    pieces=[]; start=0; level=0; quoted=False
    for i, c in enumerate(text):
        if c=="'": quoted=not quoted
        elif not quoted:
            if c in '([': level+=1
            elif c in ')]': level-=1
            elif level == 0 and c == delimiter:
                pieces.append(text[start:i].strip()); start=i+1
        if level < 0: raise ValueError('Unbalanced input')
    if level or quoted: raise ValueError('Unclosed input')
    pieces.append(text[start:].strip())
    return pieces

def read(path):
    source=re.sub(r'%[^\n]*','',path.read_text())
    result=[]
    for command in split_top(source,'.'):
        if not command: continue
        if not (command.startswith('thf(') and command.endswith(')')):raise ValueError(command)
        result.append(split_top(command[4:-1],','))
    return result

def generate():
    out=['import Std']
    for input_file in sorted((ROOT/'native').glob('*.s')):
        name=input_file.stem
        original_file=ROOT/'Problems'/(name+'.p')
        params,defs,goal=Parser(original_file.read_text()).input()
        if defs: raise ValueError('Native replay expects no input definitions')
        inputs=read(original_file); proof=read(input_file)
        if [x for x in inputs if x[1]=='type'] != [x for x in proof if x[1]=='type']:
            raise ValueError('Signature mismatch')
        orig_goal,=[x for x in inputs if x[1]=='conjecture']
        given_goal,=[x for x in proof if x[1]=='conjecture']
        if given_goal!=[*orig_goal,f"file('{name}.p',{orig_goal[0]})"]:
            raise ValueError('Source conjecture mismatch')
        name_space='TSTP'+name.replace('^','_')
        args=' '.join(p[1:].split()[0] for p in params)
        out.append('namespace '+name_space)
        seen=set(); last=None
        for line in proof:
            if line[1] in ('type','conjecture'):continue
            step,role,formula,just=line
            if role!='plain' or step in seen:raise ValueError('Invalid step')
            infer=re.fullmatch(r'inference\((\w+),\[status\(thm\)\],\[([\w,]*)\]\)',just)
            if not infer:raise ValueError(just)
            deps=infer[2].split(',') if infer[2] else []
            if set(deps)-seen:raise ValueError('Unknown parent')
            _,_,term=Parser(f'thf(x,conjecture,{formula}).').input()
            out.append(f'theorem {step} '+' '.join(params)+f' : {term} := by')
            for dep in deps:
                out.append(f'  have {dep} := {name_space}.{dep} {args}')
            out.append('  '+(ROOT/'native'/(step+'.txt')).read_text().rstrip())
            out.append(f'#print axioms {step}')
            last=term; seen.add(step)
        if last != goal:raise ValueError('Last step does not match input conjecture')
        out.append('end '+name_space)
    return '\n'.join(out)+'\n'

if __name__=='__main__':
    (ROOT/'NativeSteps.lean').write_text(generate())
