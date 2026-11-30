// Enumerate the vertices of ten scheduling polytopes using exact basis exchanges.
// Standard input has ten rows: scale, then the top left 3 by 3 entries.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <map>
#include <numeric>
#include <set>
#include <utility>
#include <vector>

constexpr int rank = 10, permutations = 24, instances = 10, width = permutations + instances;
using Table = std::array<std::array<int64_t,width>,rank>;
using Labels = std::array<int,rank>;
// The sorted positive (permutation, numerator) pairs followed by their common divisor.
using Schedule = std::pair<std::vector<std::pair<int,int64_t>>,int64_t>;
std::array<int,instances> minimum;
std::array<std::set<Schedule>,instances> shortest;
std::array<uint64_t,instances> feasible{};
uint64_t bases = 0;

void record(const Table& coefficients, const Labels& labels, int64_t det) {
    ++bases;
    for (int j=0; j<instances; ++j) {
        const int col = permutations+j;
        int size = 0;
        bool valid = true;
        for (int r=0; r<rank; ++r) {
            int64_t v = coefficients[r][col];
            if (v && ((v < 0) != (det < 0))) { valid=false; break; }
            size += v!=0;
        }
        if (!valid) continue;
        ++feasible[j];
        if (size>minimum[j]) continue;
        if (size<minimum[j]) { minimum[j]=size; shortest[j].clear(); }
        int64_t common = std::abs(det);
        for (int r=0;r<rank;++r) common=std::gcd(common,coefficients[r][col]);
        Schedule result;
        result.second=std::abs(det)/common;
        for (int r=0;r<rank;++r) if (coefficients[r][col])
            result.first.emplace_back(labels[r],std::abs(coefficients[r][col])/common);
        std::sort(result.first.begin(),result.first.end());
        shortest[j].insert(std::move(result));
    }
}

void visit(const Table& current, Labels& labels, int64_t det, int first, int remaining) {
    if (remaining==0) { record(current,labels,det); return; }
    for (int p=first;p<=permutations-remaining;++p) {
        int pivot=0;
        while (pivot<rank && (labels[pivot]>=0 || current[pivot][p]==0)) ++pivot;
        if (pivot==rank) continue;
        const int64_t nextdet=current[pivot][p];
        Table next{};
        // Earlier columns and selected permutation columns are never queried again.
        for (int r=0;r<rank;++r) for (int c=p+1;c<width;++c) {
            if (r==pivot) { next[r][c]=current[r][c]; continue; }
            const int64_t v=nextdet*current[r][c]-current[r][p]*current[pivot][c];
            assert(v%det==0);
            next[r][c]=v/det;
        }
        labels[pivot]=p;
        visit(next,labels,nextdet,p+1,remaining-1);
        labels[pivot]=-1;
    }
}

int main() {
    Table initial{};
    std::array<int,4> perm{0,1,2,3};
    int p=0;
    do {
        initial[0][p]=1;
        for (int i=0;i<3;++i) if (perm[i]<3) initial[1+3*i+perm[i]][p]=1;
        ++p;
    } while (std::next_permutation(perm.begin(),perm.end()));
    for (int j=0;j<instances;++j) for (int i=0;i<rank;++i)
        if (!(std::cin>>initial[i][permutations+j])) return 2;
    minimum.fill(rank+1);
    Labels labels;
    labels.fill(-1);
    visit(initial,labels,1,0,rank);
    std::cout << "bases " << bases << '\n';
    for (int j=0;j<instances;++j) {
        std::cout << "instance " << j+1 << ' ' << minimum[j] << ' ' << feasible[j] << ' ' << shortest[j].size() << '\n';
        for (const auto& [terms,den] : shortest[j]) {
            std::cout << "schedule " << den;
            for (const auto& [idx,num] : terms) std::cout << ' ' << idx << ' ' << num;
            std::cout << '\n';
        }
    }
}
