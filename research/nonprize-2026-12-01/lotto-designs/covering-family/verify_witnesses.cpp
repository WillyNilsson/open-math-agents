#include <bit>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

// Directly enumerates EVERY six-subset; independent of membership-type checks.
int main(int argc, char **argv) {
    uint64_t grand_total = 0;
    for (int file = 1; file < argc; ++file) {
        std::ifstream in(argv[file]);
        if (!in) return 2;
        int v = 0, k = 0, t = 0, m = 0;
        std::string line;
        std::vector<uint64_t> blocks;
        while (std::getline(in, line)) {
            if (line.empty()) continue;
            auto colon = line.find(':');
            if (colon != std::string::npos) {
                int value = std::stoi(line.substr(colon + 1));
                if (line[0] == 'v') v = value;
                if (line[0] == 'k') k = value;
                if (line[0] == 't') t = value;
                if (line[0] == 'm') m = value;
            } else {
                std::istringstream parser(line);
                uint64_t mask = 0;
                int point, count = 0;
                while (parser >> point) {
                    if (point < 1 || point > v || point > 63) return 3;
                    uint64_t bit = uint64_t(1) << (point - 1);
                    if (mask & bit) return 3;
                    mask |= bit;
                    ++count;
                }
                if (count != k) return 3;
                blocks.push_back(mask);
            }
        }
        if (v < 6 || v > 63 || t != 3 || m != 6 || blocks.size() != 5) return 3;
        uint64_t count = 0, end = uint64_t(1) << v;
        for (uint64_t selection = 63; selection < end;) {
            bool covered = false;
            for (auto block : blocks) {
                if (std::popcount(block & selection) >= 3) {covered = true; break;}
            }
            if (!covered) {std::cerr << "Uncovered in " << argv[file] << '\n';return 1;}
            ++count;
            uint64_t low = selection & -selection;
            uint64_t raised = selection + low;
            selection = raised | (((raised ^ selection) >> 2) / low);
        }
        std::cout << argv[file] << ": " << count << " six-subsets; covered\n";
        grand_total += count;
    }
    std::cout << "TOTAL: " << grand_total << " six-subsets; all covered\n";
}
