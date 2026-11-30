"""Facet-to-facet recursion on the number of options, using exact rational arithmetic.

A child inequality is pulled into each possible full-menu endpoint class. Positive
circuits glue the child inequalities into observable parent inequalities. The
implementation can store factorially many child-ray images in the parent.
"""
import argparse
import json
from dataclasses import dataclass
from functools import lru_cache
from itertools import combinations, permutations
from sympy import Matrix, diag, eye, zeros
from facets import coordinates, primitive


@dataclass
class Cone:
    embedding: Matrix           # intrinsic coordinates -> reported coordinates including mass
    facets: Matrix              # one NONNEGATIVE homogeneous form in intrinsic coordinates per row
    rays: Matrix                # columns generate the child cone


def child_map(n, top, bottom):
    """Linear homogeneous map for inserting a specified first and last item."""
    remaining = [x for x in range(n) if x not in (top, bottom)]
    local = {x: i for i,x in enumerate(remaining)}
    small = coordinates(n-2)
    lookup = {c: i+1 for i,c in enumerate(small)}
    large = coordinates(n)
    transform = zeros(len(large)+1,len(small)+1)
    transform[0,0] = 1
    for k, (menu,a,b) in enumerate(large, 1):
        if (top in menu and a != top) or (bottom in menu and b != bottom):
            continue
        inside = tuple(local[x] for x in menu if x in local)
        if (top in menu and bottom in menu) or len(inside) < 2:
            transform[k,0] = 1
            continue
        if top in menu:
            reports = [(u,local[b]) for u in inside if u != local[b]]
        elif bottom in menu:
            reports = [(local[a],v) for v in inside if v != local[a]]
        else:
            reports = [(local[a],local[b])]
        for u,v in reports:
            transform[k,lookup[inside,u,v]] = 1
    return transform


class CircuitStep:
    def __init__(self,n,child):
        self.n, self.child = n, child
        self.blocks = [child_map(n,a,b)*child.embedding for a,b in permutations(range(n),2)]
        combined = Matrix.hstack(*self.blocks)
        self.embedding = combined[:,list(combined.rref()[1])]
        self.rows = list(self.embedding.T.rref()[1])
        self.decoder = self.embedding[self.rows,:].inv()
        self.intrinsic = self.decoder*combined[self.rows,:]
        self.form_map = diag(*([child.facets.T]*len(self.blocks)))
        equations = self.intrinsic.nullspace()
        self.compatibility = (Matrix.hstack(*equations).T*self.form_map if equations
                              else zeros(0,self.form_map.cols))
        self.independent = list(self.intrinsic.rref()[1])
        self.solve_form = self.intrinsic[:,self.independent].inv().T

    def selected_circuit(self, subset):
        """Positive circuit with the indicated support, or None."""
        if not subset:
            return None
        kernel = self.compatibility[:,list(subset)].nullspace()
        if len(kernel) != 1:
            return None
        alpha = kernel[0]
        if all(v<0 for v in alpha):
            alpha = -alpha
        if not all(v>0 for v in alpha):
            return None
        local_forms = self.form_map[:,list(subset)]*alpha
        u = self.solve_form*local_forms[self.independent,:]
        if self.intrinsic.T*u != local_forms:
            raise AssertionError("incompatible local forms")
        return u

    def dimension_test(self, u):
        """Dimension of the span of tight rays, via child faces."""
        width = self.child.embedding.cols
        rays = []
        for j in range(len(self.blocks)):
            block = self.intrinsic[:,j*width:(j+1)*width]
            block_rays = block*self.child.rays
            scores = u.T*block_rays
            if any(v<0 for v in scores):
                raise AssertionError("invalid inequality")
            rays.extend(block_rays[:,i] for i,v in enumerate(scores) if v==0)
        return Matrix.hstack(*rays).rank() if rays else 0

    def facet_stream(self):
        seen = set()
        max_size = min(self.compatibility.cols,self.compatibility.rank()+1)
        for size in range(1,max_size+1):
            for subset in combinations(range(self.compatibility.cols),size):
                u = self.selected_circuit(subset)
                if u is None:
                    continue
                form = primitive(u)
                if form in seen:
                    continue
                seen.add(form)
                if self.dimension_test(u) == self.embedding.cols-1:
                    yield form


@lru_cache(None)
def system(n):
    if n<2:
        return Cone(eye(1),eye(1),eye(1))
    step = CircuitStep(n,system(n-2))
    width = step.child.embedding.cols
    rays = Matrix.hstack(*(step.intrinsic[:,j*width:(j+1)*width]*step.child.rays
                           for j in range(len(step.blocks))))
    return Cone(step.embedding,Matrix(list(step.facet_stream())),rays)


def observable_catalog(n):
    """Write equations and irredundant inequalities directly in survey probabilities."""
    if n < 2:
        raise ValueError("expected at least two items")
    cone = system(n)
    basis = cone.embedding
    pivot = list(basis.T.rref()[1])
    decoder = basis[pivot, :].inv()
    embedding = basis * decoder
    # The independent observables x[pivot] reconstruct every coordinate of x.
    print(json.dumps({
        "items": n,
        "coordinates": ["mass", *coordinates(n)],
        "mass": 1,
        "pivot_indices": pivot,
        "reconstruction": [[str(v) for v in row] for row in embedding.tolist()],
        "equations": "x = reconstruction * x[pivot_indices]",
        "inequalities": "coefficients * x[pivot_indices] >= 0",
    }))
    for row in cone.facets.tolist():
        print(json.dumps({"coefficients": primitive(Matrix([row]) * decoder)}))


def check():
    for n in (2,3,4):
        cone = system(n)
        assert cone.facets.rows == {2:2,3:6,4:144}[n]
        print(f"{n} alternatives: dimension {cone.embedding.cols-1}, {cone.facets.rows} facets")
    # Construct the five-item compatibility matrix without generating the whole catalog.
    step = CircuitStep(5,system(3))
    print("5 alternatives: dimension",step.embedding.cols-1,
          "compatibility rank",step.compatibility.rank(),"columns",step.compatibility.cols)
    assert (step.embedding.cols,step.compatibility.rank(),step.compatibility.cols)==(86,34,120)
    from certify_five import facet_score
    letters = "abcde"
    def convert(coordinate):
        menu,a,b = coordinate
        return tuple(letters[i] for i in menu),letters[a],letters[b]
    observable = Matrix([0]+[facet_score(convert(c)) for c in coordinates(5)])
    intrinsic_form = step.embedding.T*observable
    local_forms = step.intrinsic.T*intrinsic_form
    # The three-item child is a simplex: its six forms are a basis.
    alpha = step.form_map.inv()*local_forms
    support = tuple(i for i,v in enumerate(alpha) if v)
    u = step.selected_circuit(support)
    assert len(support)==8 and u is not None
    assert primitive(u)==primitive(intrinsic_form) and step.dimension_test(u)==85
    print("The five-item inequality comes from a positive circuit of eight child facets.")
    print("Tight homogeneous rank 85, full homogeneous rank 86.")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--check",action="store_true")
    group.add_argument("--catalog", type=int, metavar="N",
                       help="emit all observable equations and facets as JSON lines")
    args=parser.parse_args()
    if args.check:
        check()
    elif args.catalog is not None:
        observable_catalog(args.catalog)
    else:
        parser.print_help()
