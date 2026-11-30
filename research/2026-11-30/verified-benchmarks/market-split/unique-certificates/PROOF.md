# Uniqueness of the shared allocation

For each of the 32 triples in the generated part of QOBLIB Market Split, exactly one binary vector simultaneously balances all three matrices in the triple. This statement concerns three matrices together. Its proof counts their common solutions without relying on the generator, the instance comments, or a random model for the matrix entries.

Stack the three matrices into an integer matrix $A$ and their right-hand sides into $b$. Let $x$ be the proposed solution and $n$ its length. The verifier checks $Ax=b$ and each bit of $x$ directly. The certificate gives an integer matrix $K$ with $d$ rows. The following three checks establish that its rows are a basis for the full integer kernel.

1. $AK^{\mathsf T}=0$.
2. $d+\operatorname{rank}(A)=n$.
3. The row Hermite normal form of $K^{\mathsf T}$ consists of $I_d$ followed by zero rows.

The third condition implies that the columns of $K$ generate $\mathbb Z^d$. If $zK$ is integral for a rational row vector $z$, its scalar product with every column of $K$ is an integer. Since those columns generate every coordinate unit vector, $z$ has integer coordinates. Together with the rank checks, this proves that every integral vector in the kernel has a unique representation $zK$ with $z\in\mathbb Z^d$.

Put $t=2x-\mathbf1$. Every other integral solution has sign vector $t+2zK$. Each coordinate is odd. Such a vector has squared norm at most $n$ exactly when every coordinate is $-1$ or $1$. Counting common binary allocations is therefore the finite problem of counting lattice points in a closed sphere.

The verifier obtains the Gram–Schmidt squared lengths $r_i$ and coefficients $\mu_{ji}$ of the rows of $2K$ from a fraction-free triangular factorization of the integer Gram matrix. It obtains the coefficients $\tau_i$ of $t$ in the same orthogonal directions by including $t$ as the last row. Specifically, if $p_i$ is the $i$th leading Gram determinant and $L$ is the fraction-free lower triangular factor, then $r_i=p_i/p_{i-1}$, with $p_{-1}=1$, and $\mu_{ji}=L_{ji}/p_i$. The coefficient of $t$ has the same formula using the last row of $L$.

For a fixed suffix $z_{i+1},\ldots,z_{d-1}$, the contribution of direction $i$ to squared norm is

$$r_i\left(z_i+\tau_i+\sum_{j>i}z_j\mu_{ji}\right)^2.$$

The verifier chooses suffixes from right to left. It rounds each $\mu$ and $\tau$ to the nearest multiple of $1/S$, where $S=2^{20}$. After multiplying by $S$, the error in the signed coefficient is bounded by $1+\sum_{j>i}|z_j|$. Subtracting this allowance from the absolute approximate coefficient, with a lower limit of zero, gives a rigorous lower bound. The verifier also rounds $Sr_i$ down and accumulates each squared-norm contribution rounded down in units of $1/S$. It drops the nonnegative squared length of the component of $t$ perpendicular to the kernel. Consequently each pruning decision uses a lower bound on the true squared norm.

At each step, integer values for $z_i$ are tested in nondecreasing distance from the projected center. Once the lower bound exceeds $n$, every remaining value at that step is also impossible. Full-length candidates are checked coordinate by coordinate in exact integers. This procedure returned exactly one common binary allocation for every triple. The 32 complete traversals visited 284,017 nodes in total, including their roots and tested leaves.

From this directory, with Python 3 and the package `python-flint`, the following command verifies all 32 certificates against the official data.

```sh
python verify_unique.py /path/to/QOBLIB/01-marketsplit/instances unique-kernels.zip
```
