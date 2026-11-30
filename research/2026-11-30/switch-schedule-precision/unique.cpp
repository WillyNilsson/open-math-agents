// Finite-field certificate for the eight-configuration lower bound in the 5 by 5 example.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <vector>

constexpr int side = 5, cells = side*side, support_size = 8;
constexpr int prime = 65521, max_columns = 35; // 34 allowed permutations, then the demand.
using Column = std::array<int,cells>;
using Table = std::array<std::array<int,max_columns>,cells>;
const Column demand{2,11,0,47,191,19,32,65,135,0,159,79,0,4,9,71,129,35,0,16,0,0,151,65,35};
std::array<int,prime> inverse{};
std::vector<int> lex_indices;
std::array<int,support_size> selected{};
std::array<bool,cells> used{};
int count = 0, hits = 0;
int64_t independent = 0;

void visit(const Table& a, int first, int depth) {
    for (int p=first;p<=count-(support_size-depth);++p) {
        int pivot=0;
        while (pivot<cells && (used[pivot] || a[pivot][p]==0)) ++pivot;
        if (pivot==cells) continue;
        selected[depth]=lex_indices[p];
        if (depth+1==support_size) {
            ++independent;
            bool in_span=true;
            for (int r=0;r<cells;++r) if (!used[r]) {
                const int64_t residual=int64_t(a[r][count])*a[pivot][p]
                                     -int64_t(a[pivot][count])*a[r][p];
                if (residual%prime) { in_span=false; break; }
            }
            if (in_span) {
                ++hits;
                std::cout << "Spanning support:";
                for (int idx:selected) std::cout << ' ' << idx;
                std::cout << '\n';
            }
            continue;
        }
        Table next{};
        for (int r=0;r<cells;++r) if (!used[r] && r!=pivot) {
            const int64_t ratio=int64_t(a[r][p])*inverse[a[pivot][p]]%prime;
            for (int c=p+1;c<=count;++c)
                next[r][c]=(a[r][c]+(prime-ratio)*a[pivot][c])%prime;
        }
        used[pivot]=true;
        visit(next,p+1,depth+1);
        used[pivot]=false;
    }
}

int main() {
    for (int f=2;f*f<=prime;++f) assert(prime%f);
    inverse[1]=1;
    for (int x=2;x<prime;++x) inverse[x]=prime-int64_t(prime/x)*inverse[prime%x]%prime;
    Table initial{};
    std::array<int,side> perm{0,1,2,3,4};
    int idx=0;
    do {
        bool allowed=true;
        for (int r=0;r<side;++r) allowed &= demand[side*r+perm[r]]>0;
        if (allowed) {
            assert(count<max_columns-1);
            for (int r=0;r<side;++r) initial[side*r+perm[r]][count]=1;
            lex_indices.push_back(idx);
            ++count;
        }
        ++idx;
    } while (std::next_permutation(perm.begin(),perm.end()));
    for (int r=0;r<cells;++r) initial[r][count]=demand[r];
    visit(initial,0,0);
    std::cout << "Allowed permutations: " << count << "\nIndependent eight-element supports: "
              << independent << "\nSpanning supports: " << hits << '\n';
    return hits==1 ? 0 : 1;
}
