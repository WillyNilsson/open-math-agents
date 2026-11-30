// Exhaust all two-buyer five-good ordinal profiles and certify every interval and every intervening point
// across the normalized budget line using integer ray masks. Requires C++20.
#include <algorithm>
#include <array>
#include <bit>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <set>
#include <vector>
using Vec=std::array<int,5>;
using U32=std::uint32_t;
using U64=std::uint64_t;

struct Fraction {int n,d; Fraction(int a,int b):n(a/std::gcd(a,b)),d(b/std::gcd(a,b)){};};
bool operator<(Fraction a,Fraction b){return a.n*b.d < b.n*a.d;}
bool operator==(Fraction a,Fraction b){return a.n==b.n && a.d==b.d;}

std::array<int,32> sums(const Vec&w) {
    std::array<int,32> s{};
    for(unsigned m=1;m<32;++m)s[m]=s[m&(m-1)]+w[std::countr_zero(m)];
    return s;
}
struct Ray {
    U32 higher,lower;       // subsets strictly dearer/cheaper than the allocation
    int cut;                // elementary budget endpoint index
};
struct TwoWords{
    U64 lo{},hi{};
    void set(int i){ if(i<64) lo|=U64(1)<<i; else hi|=U64(1)<<(i-64); }
};
struct Side {TwoWords ray[32];U32 strict[32];};
struct MarketData {
    std::vector<Vec> representatives;
    std::array<std::vector<Ray>,32> rays;
    std::vector<Fraction> endpoints;
};

MarketData read_instance() {
    MarketData data;
    int n=0; std::cin>>n; assert(n==516);
    std::set<std::array<int,32>> orders;
    for(int j=0;j<n;++j){
        Vec w;for(int&x:w)std::cin>>x;
        assert(w[0]>0 && std::is_sorted(w.begin(),w.end()));
        auto s=sums(w);auto sorted=s;std::sort(sorted.begin(),sorted.end());
        assert(std::adjacent_find(sorted.begin(),sorted.end())==sorted.end());
        std::array<int,32> rank{};
        for(int i=0;i<32;++i)rank[i]=std::lower_bound(sorted.begin(),sorted.end(),s[i])-sorted.begin();
        assert(orders.insert(rank).second);data.representatives.push_back(w);
    }
    std::array<std::vector<Vec>,5> basic;
    std::set<Fraction> cuts={Fraction(0,1),Fraction(1,6),Fraction(5,6),Fraction(1,1)};
    for(int k=1;k<=4;++k){
        int count;std::cin>>count;assert(count>0 && count<=128);
        for(int j=0;j<count;++j){
            Vec w;for(int&x:w){std::cin>>x;assert(x>=0);}
            int total=std::accumulate(w.begin(),w.end(),0);
            assert(total>0);
            basic[k].push_back(w);
            cuts.insert(Fraction(std::accumulate(w.begin(),w.begin()+k,0),total));
        }
    }
    data.endpoints.assign(cuts.begin(),cuts.end());assert(data.endpoints.size()==21);
    for(unsigned a=1;a<31;++a){
        int k=std::popcount(a);
        for(const Vec&base:basic[k]){
            Vec w;int in=0,out=k;
            for(int j=0;j<5;++j)w[j]=(a&(1U<<j))?base[in++]:base[out++];
            auto s=sums(w);Ray r{};
            for(unsigned t=0;t<32;++t){
                if(s[t]>s[a])r.higher |= 1U<<t;
                if(s[t]<s[a])r.lower |= 1U<<t;
            }
            r.cut=std::lower_bound(data.endpoints.begin(),data.endpoints.end(),Fraction(s[a],s[31]))-data.endpoints.begin();
            data.rays[a].push_back(r);
        }
        std::sort(data.rays[a].begin(),data.rays[a].end(),[](Ray l,Ray r){return l.cut<r.cut;});
    }
    return data;
}

// The buyer on the first side needs prices at least the cutoff on better
// subsets. The second buyer takes complements and needs prices at most the
// cutoff on subsets with lower own value.
Side make_side(const MarketData& data,const Vec& w,bool first){
    auto s=sums(w);Side side{};
    for(unsigned a=1;a<31;++a){
        U32 mask=0;
        for(unsigned t=0;t<32;++t)
            if(first?s[t]>s[a]:s[t]<s[a])mask|=1U<<t;
        side.strict[a]=mask;
        for(unsigned j=0;j<data.rays[a].size();++j){
            const auto& r=data.rays[a][j];
            if(!(mask&(first?r.lower:r.higher)))side.ray[a].set(j);
        }
    }
    return side;
}
int main(){
    auto data=read_instance();
    for(const auto f:data.endpoints)std::cout<<f.n<<'/'<<f.d<<' ';
    std::cout<<'\n';
    std::vector<Side> left,right;
    for(auto w:data.representatives){
        left.push_back(make_side(data,w,true));
        do {right.push_back(make_side(data,w,false));}
        while(std::next_permutation(w.begin(),w.end()));
    }
    assert(right.size()==516*120);
    // Bit 2*i denotes the interior critical point endpoints[i]; bit 2*i+1
    // denotes the whole open interval (endpoints[i], endpoints[i+1]).
    // Bits 1 through 39 span all positive normalized two-buyer budgets.
    const U64 full=(U64(1)<<40)-2;
    const auto index=[&](int numerator,int denominator){
        auto where=std::lower_bound(data.endpoints.begin(),data.endpoints.end(),
                                    Fraction(numerator,denominator));
        assert(where!=data.endpoints.end() && *where==Fraction(numerator,denominator));
        return int(where-data.endpoints.begin());
    };
    const int small=index(1,6), large=index(5,6), half=index(1,2);
    const U64 below_small=(U64(1)<<(2*small))-1;
    const U64 above_large=~((U64(1)<<(2*large+1))-1);
    const U64 extremes=full & (below_small|above_large);
    const U64 unequal=full ^ (U64(1)<<(2*half));
    U64 profiles=0,passed=0,equal_covered=0;
    for(unsigned i=0;i<left.size();++i){
        const auto& x=left[i];
        for(unsigned j=0;j<right.size();++j){
            const auto& y=right[j];U64 covered=extremes;
            for(unsigned a=1;a<31 && covered!=full;++a){
                if(x.strict[a]&y.strict[a])continue; // not Pareto-efficient
                U64 lo=x.ray[a].lo&y.ray[a].lo, hi=x.ray[a].hi&y.ray[a].hi;
                if(!(lo|hi))continue;
                unsigned left_ray=lo?std::countr_zero(lo):64+std::countr_zero(hi);
                unsigned right_ray=hi?127-std::countl_zero(hi):63-std::countl_zero(lo);
                int l=data.rays[a][left_ray].cut, r=data.rays[a][right_ray].cut;
                if(l<r)covered |= (U64(1)<<(2*r)) - (U64(1)<<(2*l+1));
            }
            ++profiles;
            if(covered&(U64(1)<<(2*half)))++equal_covered;
            if((covered&unequal)==unequal)++passed;
            else if(profiles-passed<=30)std::cout<<"uncovered "<<i<<' '<<j<<' '<<(full^covered)<<std::endl;
        }
    }
    std::cout<<"profiles "<<profiles<<" covered at every unequal budget "<<passed<<" covered at equal budgets "<<equal_covered<<std::endl;
    return passed==profiles?0:2;
}
