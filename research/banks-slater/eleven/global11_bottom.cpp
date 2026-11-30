#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>
using namespace std;
#include "check_bottom.inc"
struct Search {
 Tester checker;
 unsigned d,k,full,allchains; vector<unsigned> out,covers,losers;
 vector<uint64_t> allowed,cover_suffix;
 uint64_t all;long long paths=0,graphs=0;
 Search(unsigned d,int shard,int shards):checker(d,shard,shards),d(d),k(10-d),full((1<<d)-1),out(d),covers(),losers(k),allowed(full+1),cover_suffix(full+2){}
 void visit(unsigned i,unsigned start,uint64_t unblocked) {
  if(unblocked &~cover_suffix[start])return;
  if(i==k){if(!unblocked)checker.go(graphs,out.data(),losers,paths++);return;}
  for(unsigned x=start;x<=full;x++){
    losers[i]=x;visit(i+1,x,unblocked &~allowed[x]);
  }
 }
 void go(string const& line){
  fill(out.begin(),out.end(),0);int j=0;for(unsigned a=0;a<d;a++)for(unsigned b=a+1;b<d;b++)if(line[j++]=='1')out[a]|=1<<b;else out[b]|=1<<a;
  vector<bool> trans(full+1,true);
  for(unsigned s=0;s<=full;s++){
   bool ok=true;
   for(unsigned a=0;a<d&&ok;a++)if((s>>a)&1u)for(unsigned b=0;b<d&&ok;b++)if(((s&out[a])>>b)&1u)if(s&out[b]&~out[a]&~(1<<a)){ok=false;break;}
   trans[s]=ok;
  }
  covers.clear();
  for(unsigned s=1;s<=full;s++)if(trans[s]){
   bool maximal=true;for(unsigned z=full^s;z;z&=z-1)if(trans[s|(z&-z)]){maximal=false;break;}
   if(maximal)covers.push_back(s);
  }
  if(covers.size()>=64)abort();
  all=(1ull<<covers.size())-1;
  for(unsigned p=1;p<=full;p++){
   uint64_t m=0; for(unsigned h=0;h<covers.size();h++)if(!(covers[h]&p))m|=1ull<<h;
   allowed[p]=m;
  }
  cover_suffix[full+1]=0;for(unsigned p=full;p>0;p--)cover_suffix[p]=cover_suffix[p+1]|allowed[p];
  visit(0,1,all);graphs++;
 }
};
int main(int argc,char**argv){
 int d=stoi(argv[1]),shard=argc>2?stoi(argv[2]):0,shards=argc>3?stoi(argv[3]):1;
 Search a(d,shard,shards);string line;while(cin>>line)a.go(line);
 cout<<"d "<<d<<" base graphs "<<a.graphs<<" valid incoming multisets "<<a.paths<<" checked "<<a.checker.tested<<" outside Slater roots "<<a.checker.promising<<" disjoint "<<a.checker.disjoint<<endl;
}