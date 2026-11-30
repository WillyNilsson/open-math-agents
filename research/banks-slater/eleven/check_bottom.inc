using Vec=unsigned char __attribute__((vector_size(64)));
struct Tester {
 unsigned d,k,graphs,batches; int shard,shards;
 vector<unsigned> hist;
 long long tested=0,promising=0,disjoint=0;
 vector<Vec> insidecost;
 alignas(64) Vec dp[1<<11];
 bool can_block(unsigned av,unsigned threats, const unsigned* out) {
  if(!threats)return true;
  for(unsigned y=threats;y;y&=y-1)if(!(av & ~out[countr_zero(y)]))return false;
  for(unsigned z=av;z;z&=z-1){unsigned w=out[countr_zero(z)];if(can_block(av&w,threats&~w,out))return true;}
  return false;
 }
 Tester(unsigned d,int shard,int shards):d(d),k(10-d),graphs(1u<<(k*(k-1)/2)),batches((graphs+63)/64),shard(shard),shards(shards),hist(graphs*k),insidecost(batches*k*(1<<k)){
  for(unsigned g=0;g<graphs;g++){
   int p=0;for(unsigned a=0;a<k;a++)for(unsigned b=a+1;b<k;b++){
     if((g>>p++)&1)hist[g*k+a]|=1<<b;else hist[g*k+b]|=1<<a;
   }
  }
  for(unsigned b=0;b<batches;b++)for(unsigned i=0;i<k;i++)for(unsigned s=0;s<(1u<<k);s++){
    Vec v{};for(unsigned lane=0;lane<64;lane++)v[lane]=popcount(s&hist[((64*b+lane)%graphs)*k+i]);
    insidecost[(b*k+i)*(1<<k)+s]=v;
  }
 }
 void go(unsigned base_index,unsigned const* own,vector<unsigned> const& losses,long long index) {
  if(index%shards!=shard)return;
  unsigned full=(1<<11)-1,ix=1<<10,m=(1<<k)-1;
  unsigned out[11]{},in[11]{};
  for(unsigned a=0;a<d;a++)out[k+a]=own[a]<<k;
  out[10]=((1<<d)-1)<<k;
  for(unsigned j=0;j<k;j++){
    out[j]|=ix;
    for(unsigned a=0;a<d;a++)if(losses[j]&(1<<a))out[k+a]|=1<<j;
    else out[j]|=1<<(a+k);
  }
  for(unsigned i=0;i<11;i++) {
    in[i]=full&~(out[i]|(1<<i));
    if(i<k)in[i]&=~m;
  }
  // Base rows of the DP omit internal comparisons between incoming vertices.
  unsigned char cost[11][2048];
  for(unsigned i=0;i<11;i++)for(unsigned s=0;s<=full;s++)cost[i][s]=popcount(out[i]&s);
  Vec root[11];
  for(unsigned b=0;b<batches;b++) {
    auto const *extra=insidecost.data()+b*k*(1<<k);
    dp[0]=Vec{};
    for(unsigned s=1;s<=full;s++) {
      Vec best=Vec{}+static_cast<unsigned char>(120);
      for(unsigned t=s;t;t&=t-1) {
        unsigned i=countr_zero(t),prev=s^(1<<i);
        Vec v=dp[prev]+cost[i][s];
        if(i<k)v+=extra[i*(1<<k)+(s&m)];
        best=(best<v)?best:v;
        
      }
      dp[s]=best;
    }
    for(unsigned i=0;i<11;i++){
      root[i]=dp[full^(1<<i)]+static_cast<unsigned char>(popcount(in[i]&full));
      if(i<k)root[i]+=static_cast<unsigned char>(k-1)-extra[i*(1<<k)+m];
    }
    auto xfirst=dp[full]==root[10];
    uint64_t mask=0;
    // Each true lane in the comparison is an all-one byte.
    for(unsigned j=0;j<min(64u,graphs);j++)if(xfirst[j])mask|=1ull<<j;
    while(mask) {
     unsigned lane=countr_zero(mask);mask&=mask-1;
     unsigned g=(b*64+lane)%graphs;promising++;
     unsigned allout[11];copy(out,out+11,allout);
     for(unsigned i=0;i<k;i++)allout[i]|=hist[g*k+i];
     cout<<"OUTSIDER";
     for(unsigned v:allout)cout<<' '<<v;
     cout<<'\n';
     bool common=false;
     for(unsigned i=0;i<11&&!common;i++)if(root[i][lane]==root[10][lane])
        common=can_block(allout[i],full&~(allout[i]|(1<<i)),allout);
     if(!common){cout<<"WITNESS";for(unsigned v:allout)cout<<' '<<v;cout<<endl;disjoint++;}
    }
    tested+=min(64u,graphs);
  }
 }
};
