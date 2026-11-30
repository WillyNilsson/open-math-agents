// Independent positive-certificate check for two buyers and five goods.
// Compile: c++ -std=c++20 -O3 independent.cpp -o check && ./check
// Every affordability check uses integer sums or cross-multiplication.
#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <iostream>
#include <map>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>

using Weights = std::array<int,5>;
using Bundles = std::array<int,32>;
using Bits = std::uint64_t;
constexpr int all = 31;
struct Fraction { int n,d; };
bool operator<(Fraction x, Fraction y) { return x.n*y.d < y.n*x.d; }
bool operator==(Fraction x, Fraction y) { return x.n*y.d == y.n*x.d; }

Bundles sums(const Weights& w) {
    Bundles result{};
    for (int b = 0; b <= all; ++b)
        for (int i = 0; i < 5; ++i)
            if (b & (1 << i)) result[b] += w[i];
    return result;
}
Bundles ranking(const Bundles& u) {
    Bundles order;
    std::iota(order.begin(), order.end(), 0);
    std::sort(order.begin(),order.end(),[&](int a,int b){return u[a]<u[b];});
    return order;
}
std::vector<Weights> ordinal_types() {
    // Conder and Slinko, Theorem 18: exactly 516 strict representable
    // subset orderings when the five singleton values are in increasing order.
    std::map<Bundles,Weights> found;
    for (int e=5; e<=65 && found.size()<516; ++e)
        for (int d=4; d<e; ++d) for(int c=3; c<d; ++c)
            for(int b=2; b<c; ++b) for(int a=1; a<b; ++a) {
                Weights w{a,b,c,d,e};
                auto u=sums(w), order=ranking(u);
                bool strict=true;
                for (int j=1;j<32;++j) if(u[order[j]]==u[order[j-1]]) strict=false;
                if(strict) found.emplace(order,w);
            }
    if(found.size()!=516) throw std::runtime_error("incomplete valuation enumeration");
    std::vector<Weights> out;
    for(const auto& entry:found) out.push_back(entry.second);
    return out;
}
// A small grid of prices is enough. Keep grid points with four independent
// tight constraints to make the search faster. This filter can only discard
// certificates. Its completeness is unnecessary for the positive theorem.
int mod101(int n) { return (n%101+101)%101; }
bool use_price(const Weights& p,const Bundles& prices,int a) {
    std::array<Weights,5> basis{};
    int rank=0;
    auto add=[&](Weights row){
        for(int i=0;i<5;++i) {
            if(!row[i]) continue;
            if(!basis[i][i]) {basis[i]=row; ++rank; return;}
            int x=row[i], y=basis[i][i];
            for(int j=i;j<5;++j) row[j]=mod101(y*row[j]-x*basis[i][j]);
        }
    };
    for(int j=0;j<5;++j) if(!p[j]) {Weights e{};e[j]=1;add(e);}
    for(int t=0;t<=all && rank<4;++t) if(prices[a]==prices[t] && a!=t) {
        Weights v{};
        for(int j=0;j<5;++j) v[j]=mod101(((t>>j)&1)-((a>>j)&1));
        add(v);
    }
    return rank>=4;
}
struct Price { Bundles sum; Fraction share; int pos; };
using Prices=std::array<std::vector<Price>,32>;
struct PairBits { Bits part[2]{}; };
struct Buyer {
    Bundles utility,order;
    std::array<PairBits,32> eligible{};
};
Buyer describe(const Weights& w,const Prices& prices,bool take_complement) {
    Buyer b{}; b.utility=sums(w); b.order=ranking(b.utility);
    for(int a=1;a<all;++a){
        int owned=take_complement?(all^a):a;
        for(unsigned i=0;i<prices[a].size();++i) {
            const auto& p=prices[a][i].sum;
            bool ok=true;
            for(int t=0;t<=all;++t)
                if(b.utility[t]>b.utility[owned] && p[t]<p[owned]) {ok=false;break;}
            if(ok) b.eligible[a].part[i/64] |= Bits(1)<<(i%64);
        }
    }
    return b;
}
int main() {
    auto types=ordinal_types();
    Prices prices;
    std::set<Fraction> endpoints{{0,1},{1,6},{1,2},{5,6},{1,1}};
    for(int code=1;code<1024;++code){
        Weights w{}; int divisor=0;
        for(int j=0;j<5;++j) {w[j]=(code>>(2*j))&3;divisor=std::gcd(divisor,w[j]);}
        if(divisor!=1) continue;
        auto p=sums(w);
        for(int a=1;a<all;++a) if(use_price(w,p,a)) {
            Fraction share{p[a],p[all]};
            prices[a].push_back({p,share,0}); endpoints.insert(share);
        }
    }
    if(endpoints.size()>32) throw std::runtime_error("fraction mask too small");
    auto position=[&](Fraction x){return 2*int(std::distance(endpoints.begin(), endpoints.find(x)));};
    for(int a=1;a<all;++a) {
        if(prices[a].size()>128) throw std::runtime_error("price bitset too small");
        for(auto& p:prices[a]) p.pos=position(p.share);
        std::sort(prices[a].begin(),prices[a].end(),[](const Price& x,const Price& y){return x.pos<y.pos;});
    }
    std::vector<Buyer> left,right;
    for(auto w:types){
        left.push_back(describe(w,prices,false));
        do {right.push_back(describe(w,prices,true));} while(std::next_permutation(w.begin(),w.end()));
    }
    if(right.size()!=61920) throw std::runtime_error("incomplete right-buyer types");
    // Even positions stand for exact rational shares; odd positions for
    // all shares strictly between two consecutive rationals.
    auto interior=[](int l,int r)->Bits{return l+1>=r?0:(Bits(1)<<r)-(Bits(1)<<(l+1));};
    int end=position({1,1}), half=position({1,2});
    Bits full=interior(0,end), equal_budget=Bits(1)<<half;
    Bits extremes=interior(0,position({1,6}))|interior(position({5,6}),end);
    std::uint64_t profiles=0, covered_equal=0;
    for(const auto& x:left) for(const auto& y:right) {
        Bits covered=extremes;
        int record=-1;
        // As v2(A) increases, the records of v1(A) are exactly the
        // Pareto-efficient splits (A, complement(A)) for strict rankings.
        for(int a:y.order) {
            if(x.utility[a]<=record) continue;
            record=x.utility[a];
            if(a==0 || a==all) continue;
            Bits lo=x.eligible[a].part[0]&y.eligible[a].part[0];
            Bits hi=x.eligible[a].part[1]&y.eligible[a].part[1];
            if(!lo && !hi) continue;
            int i=lo?std::countr_zero(lo):64+std::countr_zero(hi);
            int j=hi?127-std::countl_zero(hi):63-std::countl_zero(lo);
            covered |= interior(prices[a][i].pos,prices[a][j].pos);
            if(covered==full) break;
        }
        if((covered|equal_budget)!=full) throw std::runtime_error("uncovered unequal budget");
        ++profiles;
        if(covered&equal_budget) ++covered_equal;
    }
    std::cout<<"Sorted additive types "<<types.size()<<", labeled types "<<right.size()
             <<", distinct budget endpoints "<<endpoints.size()<<"\n";
    std::cout<<"All "<<profiles<<" profiles passed at every unequal positive budget.\n";
    std::cout<<"Equal-budget coverage: "<<covered_equal<<" certified, "
             <<profiles-covered_equal<<" without a certificate.\n";
}
