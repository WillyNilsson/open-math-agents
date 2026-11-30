# Independent reading of the eleven archive statements

The C program traverses the actual abstract syntax tree returned by the TPTP project's JJParser. That library determines every binder, scope, application, connective and declaration role. The Python driver uses this output to generate a Lean comparison against each delivered statement. Conjunction or disjunction chains can be grouped in different directions. Lean proves the needed reassociations. The comparisons for the four non-algebra problems reuse the checked theorem at precisely the type read via JJParser.

We tested JJParser revision [b68947d](https://github.com/TPTPWorld/JJParser/tree/b68947d144008b1dfcc4a28a7782b4aa358b58f2). A replay of the bundled statements needs only Lean and Python. To regenerate the independent parse from scratch, build the pinned parser first. Run these commands from the top of this certificate package on a system with GCC and the libcurl development files. Use a fresh JJParser checkout.

    jj=/absolute/path/to/JJParser
    make -C "$jj" JJPARSER="$jj"
    gcc -O2 -Wall -I"$jj" independent-parse/read_ast.c "$jj"/*.o -lcurl -lm -o /tmp/tps-read-ast
    python3 independent-parse/build_audit.py /tmp/tps-read-ast algebra/Problems standard-problems/Problems > /tmp/tps-jj.lean
    cmp /tmp/tps-jj.lean independent-parse/Independent.lean
    sh replay.sh

The recorded independent comparison covers the eleven original inputs. Any proposed amendment is labeled separately.
