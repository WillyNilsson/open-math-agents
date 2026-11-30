// Enumerate the rational hyperplanes spanned by nine linearly independent
// columns of the 4-by-4 permutation-matrix configuration.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <limits>
#include <map>
#include <numeric>

namespace {
constexpr int dimension = 10;
constexpr int permutation_count = 24;
constexpr int width = permutation_count + dimension;
using Integer = std::int64_t;
using Mask = std::uint32_t;
using Normal = std::array<Integer, dimension>;
using Row = std::array<Integer, width>;
using Matrix = std::array<Row, dimension>;
std::map<Mask, Normal> hyperplanes;

void record_hyperplane(const Matrix& matrix, Mask used_rows) {
    int remaining = 0;
    while ((used_rows >> remaining) & 1u) ++remaining;
    const Row& evaluations = matrix[remaining];

    Mask zero_set = 0;
    for (int column = 0; column < permutation_count; ++column) {
        if (evaluations[column] == 0) zero_set |= Mask{1} << column;
    }
    if (hyperplanes.count(zero_set)) return;

    Normal normal{};
    std::copy_n(evaluations.begin() + permutation_count, dimension, normal.begin());
    Integer divisor = 0;
    for (Integer entry : normal) divisor = std::gcd(divisor, entry);
    assert(divisor > 0);
    auto first_nonzero = std::find_if(normal.begin(), normal.end(),
                                      [](Integer entry) { return entry != 0; });
    if (*first_nonzero < 0) divisor = -divisor;
    for (Integer& entry : normal) entry /= divisor;
    hyperplanes.emplace(zero_set, normal);
}

void eliminate(Row& row, const Row& pivot_row, int column) {
    Integer divisor = std::gcd(pivot_row[column], row[column]);
    Integer left = pivot_row[column] / divisor;
    Integer right = row[column] / divisor;
    Integer content = 0;
    for (int j = 0; j < width; ++j) {
        // Widen products before subtraction. Exclude INT64_MIN as well so std::gcd
        // always takes absolute values representable in Integer.
        __int128 value = static_cast<__int128>(left) * row[j] -
                         static_cast<__int128>(right) * pivot_row[j];
        assert(value > std::numeric_limits<Integer>::min());
        assert(value <= std::numeric_limits<Integer>::max());
        row[j] = static_cast<Integer>(value);
        content = std::gcd(content, row[j]);
    }
    assert(content != 0);
    if (content > 1) {
        for (Integer& entry : row) entry /= content;
    }
}

void enumerate(const Matrix& matrix, int rank, int first_column, Mask used_rows) {
    if (rank == dimension - 1) {
        record_hyperplane(matrix, used_rows);
        return;
    }
    int still_required = dimension - 1 - rank;
    for (int column = first_column; column <= permutation_count - still_required; ++column) {
        int pivot = 0;
        while (pivot < dimension &&
               (((used_rows >> pivot) & 1u) || matrix[pivot][column] == 0)) {
            ++pivot;
        }
        if (pivot == dimension) continue;
        Matrix reduced = matrix;
        for (int row = 0; row < dimension; ++row) {
            if (row != pivot && ((used_rows >> row) & 1u) == 0 && matrix[row][column] != 0) {
                eliminate(reduced[row], matrix[pivot], column);
            }
        }
        enumerate(reduced, rank + 1, column + 1, used_rows | (Mask{1} << pivot));
    }
}
}  // namespace

int main() {
    Matrix matrix{};
    std::array<int, 4> permutation{0, 1, 2, 3};
    int column = 0;
    do {
        matrix[0][column] = 1;
        for (int input = 0; input < 3; ++input) {
            int output = permutation[input];
            if (output < 3) matrix[1 + 3 * input + output][column] = 1;
        }
        ++column;
    } while (std::next_permutation(permutation.begin(), permutation.end()));
    assert(column == permutation_count);
    // The identity block tracks each row as a linear functional on the input.
    for (int i = 0; i < dimension; ++i) matrix[i][permutation_count + i] = 1;
    enumerate(matrix, 0, 0, 0);
    assert(hyperplanes.size() == 7813);
    for (const auto& [mask, normal] : hyperplanes) {
        std::cout << mask;
        for (Integer entry : normal) std::cout << ' ' << entry;
        std::cout << '\n';
    }
}
