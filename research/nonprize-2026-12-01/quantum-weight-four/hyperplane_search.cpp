#include <algorithm>
#include <array>
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;

int main(int argc,char**argv){
 if(argc!=4){cerr<<"usage: hyperplane_search graphs.txt output.csv witness.txt\n";return 2;}
 ifstream in(argv[1]);ofstream csv(argv[2]),wit(argv[3]);
 int n;in>>n;if(n<2||n>16)return 3;int N=1<<n;
 csv<<"parent,valid_hyperplanes,best_check_weight,min_parent_distance,rank_light_four\n";
 vector<int> adj(n);long long parents=0,candidates=0;int global=99;
 while(in>>adj[0]){
  for(int i=1;i<n;i++)if(!(in>>adj[i]))return 4;
  ++parents;
  for(int i=0;i<n;i++)for(int j=0;j<n;j++)if(((adj[i]>>j)&1)!=((adj[j]>>i)&1)||((adj[i]>>i)&1))return 5;
  vector<int>z(N),weight(N);vector<vector<int>>byweight(n+1);int minimum=n;
  for(int x=1;x<N;x++){int bit=countr_zero((unsigned)x);z[x]=z[x^(1<<bit)]^adj[bit];weight[x]=popcount((unsigned)(x|z[x]));byweight[weight[x]].push_back(x);minimum=min(minimum,weight[x]);}
  vector<bool>bad(N,false);vector<int>parentlow;
  auto record=[&](int syn,int x){if(syn)bad[syn]=true;else parentlow.push_back(x);};
  auto syn=[&](int p,int label){return(label&1?adj[p]:0)^(label&2?1<<p:0);};
  for(int i=0;i<n;i++)for(int a=1;a<=3;a++){
   int sa=syn(i,a),xa=(a&1)?1<<i:0;record(sa,xa);
   for(int j=i+1;j<n;j++)for(int b=1;b<=3;b++){
    int sab=sa^syn(j,b),xab=xa^((b&1)?1<<j:0);record(sab,xab);
    for(int k=j+1;k<n;k++)for(int c=1;c<=3;c++)record(sab^syn(k,c),xab^((c&1)?1<<k:0));
   }
  }
  long long valid=0;int best=99;int maxrankfour=0;
  for(int a=1;a<N;a++){
   if(bad[a])continue;bool good=true;
   for(int x:parentlow)if(popcount((unsigned)(a&x))&1){good=false;break;}
   if(!good)continue;
   valid++;candidates++;
   vector<int>basis(n),chosen;int rank=0,threshold=99,rankfour=0;
   for(int w=1;w<=n;w++){
    for(int x:byweight[w])if(!(popcount((unsigned)(a&x))&1)){
     int y=x;
     for(int b=n-1;b>=0;b--)if((y>>b)&1){if(basis[b])y^=basis[b];else{basis[b]=y;chosen.push_back(x);rank++;break;}}
     if(rank==n-1){threshold=w;break;}
    }
    if(w==4)rankfour=rank;
    if(threshold!=99)break;
   }
   maxrankfour=max(maxrankfour,rankfour);best=min(best,threshold);
   if(threshold<global){
    global=threshold;wit<<"n "<<n<<" parent "<<parents<<" a "<<a<<" check_weight "<<global<<"\nadj";for(int e:adj)wit<<' '<<e;wit<<"\ncoeff";for(int e:chosen)wit<<' '<<e;wit<<"\ngenerators\n";
    for(int x:chosen){for(int i=0;i<n;i++){int v=((x>>i)&1)+2*((z[x]>>i)&1);wit<<"IXZY"[v];}wit<<'\n';}wit.flush();
    cerr<<"new best n="<<n<<" parent="<<parents<<" a="<<a<<" weight="<<global<<'\n';
   }
  }
  csv<<parents<<','<<valid<<','<<(best==99?-1:best)<<','<<minimum<<','<<maxrankfour<<'\n';
 }
 cerr<<"COMPLETE parents="<<parents<<" valid_hyperplanes="<<candidates<<" global_minimum="<<global<<'\n';
 return 0;
}
