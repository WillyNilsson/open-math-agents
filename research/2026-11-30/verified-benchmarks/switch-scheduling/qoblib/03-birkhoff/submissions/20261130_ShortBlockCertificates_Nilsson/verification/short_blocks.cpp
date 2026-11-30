// Enumerate all balanced pairs of nonempty subsets with total cardinality <= cutoff.
// Each input side has at most 63 entries. Bits refer to occurrences, including repeats.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <vector>

struct Subset {
    int sum;
    std::uint64_t mask;
};

static void collect(const std::vector<int>& values, int start, int need,
                    int sum, std::uint64_t mask, int limit, std::vector<Subset>& out) {
    if (need == 0) {
        out.push_back({sum, mask});
        return;
    }
    for (int pos = start; pos + need <= static_cast<int>(values.size()); ++pos) {
        const int next = sum + values[pos];
        if (next <= limit) {
            collect(values, pos + 1, need - 1, next, mask | (std::uint64_t{1} << pos), limit, out);
        }
    }
}

static std::vector<Subset> sorted_subsets(const std::vector<int>& values, int count, int limit) {
    std::vector<Subset> out;
    collect(values, 0, count, 0, 0, limit, out);
    std::sort(out.begin(), out.end(), [](const Subset& x, const Subset& y) { return x.sum < y.sum; });
    return out;
}

static int largest_sum(std::vector<int> values, int count) {
    std::sort(values.rbegin(), values.rend());
    return std::accumulate(values.begin(), values.begin() + count, 0);
}

int main() {
    int left_size, right_size, cutoff;
    if (!(std::cin >> left_size >> right_size >> cutoff) || left_size < 1 || left_size > 63 ||
        right_size < 1 || right_size > 63 || cutoff < 2 || cutoff > 9) return 1;
    std::vector<int> left(left_size), right(right_size);
    for (auto *side : {&left, &right}) {
        for (int& v : *side) if (!(std::cin >> v) || v <= 0 || v > 10000000) return 1;
    }
    for (int i = 1; i <= std::min(cutoff - 1, left_size); ++i) {
        for (int j = 1; j <= std::min(cutoff - i, right_size); ++j) {
            auto a = sorted_subsets(left, i, largest_sum(right, j));
            auto b = sorted_subsets(right, j, largest_sum(left, i));
            std::size_t p = 0, q = 0;
            while (p < a.size() && q < b.size()) {
                if (a[p].sum < b[q].sum) { ++p; continue; }
                if (a[p].sum > b[q].sum) { ++q; continue; }
                const int sum = a[p].sum;
                std::size_t pend = p, qend = q;
                while (pend < a.size() && a[pend].sum == sum) ++pend;
                while (qend < b.size() && b[qend].sum == sum) ++qend;
                for (auto x = p; x < pend; ++x)
                    for (auto y = q; y < qend; ++y)
                        std::cout << a[x].mask << ' ' << b[y].mask << '\n';
                p = pend;
                q = qend;
            }
        }
    }
}
