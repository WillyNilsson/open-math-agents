// Enumerate every small equal-sum pair exactly, storing only subsets of the
// side with the smaller cardinality. Input: p q maxLength; p left, q right.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <unordered_map>
#include <vector>
using Mask = std::uint64_t;
struct Cell {int value; int index;};

template<class F> void subsets(const std::vector<Cell>& side, int start, int count,
                              int sum, Mask chosen, int limit, F& take) {
    if (count==0) { take(sum,chosen); return; }
    for (int j=start; j+count<=static_cast<int>(side.size()); ++j) {
        if (sum+count*side[j].value > limit) break;
        subsets(side,j+1,count-1,sum+side[j].value,chosen|(Mask{1}<<side[j].index),limit,take);
    }
}

int main() {
    int a,b,length;
    if (!(std::cin>>a>>b>>length) || a>64 || b>64) return 2;
    std::vector<Cell> sides[2];
    for (int i=0; i<2; ++i) {
        for (int j=0; j<(i==0 ? a : b); ++j) {
            int v; if (!(std::cin>>v) || v<=0) return 2;
            sides[i].push_back({v,j});
        }
        std::sort(sides[i].begin(),sides[i].end(),[](auto x,auto y){return x.value < y.value;});
    }
    for(int left=1;left<length;++left) for(int right=1;left+right<=length;++right) {
        if (left>a || right>b) continue;
        const int small=left<=right ? 0 : 1;
        const int small_count=small==0 ? left : right;
        const int large_count=small==0 ? right : left;
        int max_sum=0;
        for(int i=0;i<small_count;++i) max_sum+=sides[small][sides[small].size()-1-i].value;
        std::unordered_multimap<int,Mask> lookup;
        auto save=[&](int s,Mask m){lookup.emplace(s,m);};
        subsets(sides[small],0,small_count,0,0,max_sum,save);
        auto match=[&](int s,Mask m){
            auto hits=lookup.equal_range(s);
            for(auto it=hits.first;it!=hits.second;++it)
                std::cout<<(small==0?it->second:m)<<' '<<(small==0?m:it->second)<<'\n';
        };
        subsets(sides[1-small],0,large_count,0,0,max_sum,match);
    }
}
