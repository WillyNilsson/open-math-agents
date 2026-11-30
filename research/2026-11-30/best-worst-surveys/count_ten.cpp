// Independent direct count for the ten four-item questions, across all 10! rankings.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>

int main() {
    std::array<int, 10> order{};
    std::iota(order.begin(), order.end(), 0);
    std::array<int, 11> histogram{};
    do {
        std::array<int, 10> position{};
        for (int i = 0; i < 10; ++i) {
            position[order[i]] = i;
        }
        int points = 0;
        for (int i = 0; i < 5; ++i) {
            for (int j = i + 1; j < 5; ++j) {
                const std::array<int, 4> menu{2*i, 2*i+1, 2*j, 2*j+1};
                const auto by_position = [&](int a, int b) { return position[a] < position[b]; };
                const auto [best, worst] = std::minmax_element(menu.begin(), menu.end(), by_position);
                if (*best / 2 == i && *worst / 2 == j && *best % 2 == *worst % 2) {
                    ++points;
                }
            }
        }
        ++histogram[points];
    } while (std::next_permutation(order.begin(), order.end()));
    for (int i = 0; i <= 10; ++i) {
        std::cout << i << " " << histogram[i] << '\n';
    }
}
