#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <limits>
#include <vector>

using Integer = std::int64_t;
using Wide = __int128_t;
constexpr Integer scale = Integer{1} << 20;

struct Search {
    int rank, dimension;
    Integer budget, visited = 0, hits = 0;
    std::vector<Integer> target, diagonal, projected_target, coefficients;
    std::vector<std::vector<Integer>> basis, mu;

    void verify_point() {
        for (int i = 0; i < dimension; ++i) {
            Integer value = target[i];
            for (int j = 0; j < rank; ++j) value += 2 * coefficients[j] * basis[j][i];
            if (value != 1 && value != -1) return;
        }
        ++hits;
    }

    void visit(int i, Integer used, Integer tail_error) {
        if (++visited > budget) return;
        if (i < 0) {
            verify_point();
            return;
        }
        Integer offset = projected_target[i];
        for (int j = i + 1; j < rank; ++j) offset += mu[j][i] * coefficients[j];
        // The integer nearest -offset / scale. Ties may be rounded either way.
        Integer nearest = -offset / scale;
        if (offset + nearest * scale > scale / 2) --nearest;
        if (offset + nearest * scale < -scale / 2) ++nearest;
        Integer step = (offset + nearest * scale > 0) ? -1 : 1;
        for (Integer h = 0; ; ++h) {
            Integer k = nearest + step * ((h+1)/2) * (h%2 ? 1 : -1);
            // The exact signed coefficient times scale differs by at most tail_error.
            Integer lo = std::max<Integer>(0, std::abs(offset + k * scale) - tail_error);
            // If lo exceeds 2^36, even diagonal == 1 exceeds the entire budget for n <= 512.
            if (lo > (Integer{1} << 36)) return;
            Wide term = Wide(diagonal[i]) * lo * lo / (Wide(scale) * scale);
            if (term + used > Wide(dimension) * scale) return;
            if (std::abs(k) > 100000) throw std::runtime_error("coefficient guard");
            coefficients[i] = k;
            visit(i-1, used + Integer(term), tail_error + std::abs(k));
            if (visited > budget) return;
        }
    }
};
int main(int argc,char**argv) {
    Search s{};
    if (argc != 2 || !(std::cin >> s.rank >> s.dimension)) return 1;
    if (s.rank < 1 || s.rank > 512 || s.dimension < s.rank || s.dimension > 512) return 1;
    s.budget = std::stoll(argv[1]);
    s.target.resize(s.dimension);
    for (auto &x:s.target) std::cin >> x;
    s.basis.resize(s.rank,std::vector<Integer>(s.dimension));
    for(auto&r:s.basis)for(auto&x:r)std::cin>>x;
    s.diagonal.resize(s.rank);
    for(auto&x:s.diagonal)std::cin>>x;
    s.mu.resize(s.rank,std::vector<Integer>(s.rank));
    for(auto&r:s.mu)for(auto&x:r)std::cin>>x;
    s.projected_target.resize(s.rank);
    for(auto&x:s.projected_target)std::cin>>x;
    if(!std::cin) return 1;
    // Together with the coefficient guard these bounds keep every int64 expression exact;
    // the only wider product uses signed 128-bit arithmetic (less than 2^121).
    for(auto v:s.target) if(v < -100000 || v > 100000) return 1;
    for(auto&r:s.basis)for(auto v:r)if(v < -1000000 || v > 1000000) return 1;
    for(auto v:s.diagonal)if(v<1 || v>(Integer{1}<<48))return 1;
    for(auto&r:s.mu)for(auto v:r)if(v < -1000000000 || v > 1000000000)return 1;
    for(auto v:s.projected_target)if(v < -10000000000 || v > 10000000000)return 1;
    s.coefficients.resize(s.rank);
    s.visit(s.rank-1,0,1);
    std::cout<<s.visited<<" "<<s.hits<<" "<<(s.visited<=s.budget)<<"\n";
}
