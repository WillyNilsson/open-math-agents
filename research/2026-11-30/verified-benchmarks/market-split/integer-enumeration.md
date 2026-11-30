# Counting the binary allocations in a closed sphere

Suppose an integer matrix $A$ has $n$ columns, $Ax_0=b$, and the rows of $K$ form a basis of its integer kernel. Then each integral solution is $x=x_0+zK$ for a unique integral coordinate vector $z$. Put $y=2x_0-\mathbf1$. Each coordinate of $y+2zK$ is odd. Its squared norm is at least $n$, and equality holds exactly when each coordinate equals $1$ or $-1$. The solutions inside the closed sphere of squared radius $n$ are therefore in one-to-one correspondence with the feasible binary allocations. The same argument works from any integral particular solution, even if its entries lie outside the binary range.

## Certifying the basis

To check a proposed kernel basis with $d$ rows, the verifier multiplies $AK^\mathsf T$ exactly, checks $d+\operatorname{rank}(A)=n$, and computes the row Hermite normal form of $K^\mathsf T$. An identity block of size $d$ in that form implies that the columns of $K$ generate $\mathbb Z^d$. Consequently a rational coefficient vector $u$ with $uK$ integral must itself be integral. The rational kernel and this integrality test together certify the full integer kernel. Lattice reduction helps select an efficient basis. These exact checks establish its validity.

## The exact recursive count

The implementation in [check_uniqueness.py](check_uniqueness.py) uses the following integer version of orthogonal projection. Write $v_0,\ldots,v_{d-1}$ for the rows of $2K$, and append $v_d=y$. Let $D_j$ be the leading Gram determinant of the first $j$ vectors, with $D_0=1$. Fraction-free elimination of the Gram matrix gives integers $T_{ij}$ such that, for $i>j$, the Gram–Schmidt coefficient of $v_i$ along the $j$th orthogonal direction is $T_{ij}/D_{j+1}$. The squared length of that orthogonal direction is $D_{j+1}/D_j$. These identities follow from elimination of the first $j$ coordinates in the Gram matrix: the remaining inner products are their Schur complement with common denominator $D_j$.

Start by subtracting the squared length of the component of $y$ perpendicular to the kernel span. The remaining squared-norm budget is $R_d/D_d$, where $R_d=nD_d-D_{d+1}$. When assigning $z_j$, the larger-index coordinates have already been fixed. Set

$$s=T_{dj}+\sum_{i=j+1}^{d-1} z_iT_{ij}.$$

If the incoming budget is $R_{j+1}/D_{j+1}$, subtracting the contribution of direction $j$ shows that exactly the following integers require further examination:

$$
(D_{j+1} z_j+s)^2 \le R_{j+1} D_j .
$$

Both endpoints are obtained by integer square root and integer division. The next numerator is

$$R_j=\frac{R_{j+1}D_j-(D_{j+1}z_j+s)^2}{D_{j+1}}.$$

The algorithm checks divisibility at every step. A leaf represents all coordinates of one lattice point. Appending this coordinate exhausts every integer in the permissible interval. Disjoint branches assign different coordinates, so recursion counts every point in the closed sphere exactly once, including points on its boundary. The second implementation uses a different basis and conservative, outward bounds before checking candidate points exactly. [Certificate verifier and derivation](unique-certificates/PROOF.md)
