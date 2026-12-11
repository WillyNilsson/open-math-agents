// Original implementation for Bacon's open 3 x 3 x 3 XX/ZZ cube.
// Willy Nilsson directed; ChatGPT implemented and checked the calculation.
// SPDX-License-Identifier: Apache-2.0
#include <cstdint>
#include <cstddef>

namespace {
constexpr std::uint32_t count = 1u << 22;
constexpr unsigned free_sites[22] = {1,3,4,5,6,7,9,10,11,12,13,14,15,16,18,19,20,21,22,23,24,25};
unsigned index(unsigned x, unsigned y, unsigned z) { return 9*x+3*y+z; }
std::uint32_t representative(std::uint32_t n, unsigned sector) {
  std::uint32_t s=0;
  for(unsigned k=0;k<22;++k) s |= ((n>>k)&1u)<<free_sites[k];
  for(unsigned x=0;x<3;++x) {
    auto other=(s>>(9*x))&255u;
    auto bit=(__builtin_popcount(other)^(sector>>x))&1u;
    s |= bit<<(9*x+8);
  }
  return s;
}
std::uint32_t packed(std::uint32_t s) {
  std::uint32_t generators[2]={0,0};
  for(unsigned k=0;k<27;++k) {
    if(k%3 != 2) generators[0] |= 1u<<k;
    if(k%3 != 0) generators[1] |= 1u<<k;
  }
  if(s&1u) s ^= generators[0];
  if(s&4u) s ^= generators[1];
  std::uint32_t n=0;
  for(unsigned k=0;k<22;++k) n |= ((s>>free_sites[k])&1u)<<k;
  return n;
}
}

extern "C" {
void cube_flips(std::uint32_t* flips) {
  unsigned k=0;
  for(unsigned x=0;x<3;++x) for(unsigned y=0;y<3;++y) for(unsigned z=0;z<3;++z) {
    auto a=index(x,y,z);
    if(y<2) flips[k++]=packed((1u<<a)|(1u<<index(x,y+1,z)));
    if(z<2) flips[k++]=packed((1u<<a)|(1u<<index(x,y,z+1)));
  }
}
void cube_diagonal(unsigned sector, double* diagonal) {
  #pragma omp parallel for schedule(static)
  for(std::uint32_t n=0;n<count;++n) {
    auto s=representative(n,sector);
    int diagonal_value=36;
    for(unsigned x=0;x<3;++x) for(unsigned y=0;y<3;++y) for(unsigned z=0;z<3;++z) {
      auto a=index(x,y,z);
      if(x<2) diagonal_value += 1-2*int(((s>>a)^(s>>index(x+1,y,z)))&1u);
      if(y<2) diagonal_value += 1-2*int(((s>>a)^(s>>index(x,y+1,z)))&1u);
    }
    diagonal[n]=double(diagonal_value);
  }
}
void cube_apply(const double* diagonal, const std::uint32_t* flips,
                const double* input, double* output) {
  #pragma omp parallel for schedule(static)
  for(std::uint32_t n=0;n<count;++n) {
    double s=diagonal[n]*input[n];
    for(unsigned k=0;k<36;++k) s+=input[n^flips[k]];
    output[n]=s;
  }
}
}
