# Seven checked answers to SAIR research problems in equational logic

Each question asks whether one identity in a binary operation forces another identity in every magma. A magma is a set with one binary operation. All seven answers are **false**. The unchanged SAIR Stage 2 judge generated the exact theorem for each input, type-checked the Lean certificate and returned `accepted` under the organizer's default proof policy. Five records are from the official Stage 2 research evaluation set and two are from the public research-hard set. The original records were published without ground truth. These are local replays after the competition closed. Earlier solutions to particular implications may exist. [Dataset](https://huggingface.co/datasets/SAIRfoundation/equational-theories-selected-problems/tree/cf2e964ae911e21421bc9dbf7e28cc8df7291983) · [Official judge](https://github.com/SAIRcompetition/equational-theories-lean-stage2/tree/817a4653bf762584931d49c6714c9fcfab7df66a) · [Competition](https://competition.sair.foundation/competitions/mathematics-distillation-challenge-equational-theories-stage2/overview)

| Set and record | Proposed implication | Witness values for (x,y,z) | Required x | Actual right side |
|---|---|---|---:|---:|
| Stage 2 research 0034 | E13102 ⇒ E12294 | (0,0,1) | 0 | −1/4 |
| Stage 2 research 0041 | E20911 ⇒ E34778 | (0,0,1) | 0 | 1/2 |
| Stage 2 research 0058 | E25087 ⇒ E39485 | (0,0,1) | 0 | −1/4 |
| Stage 2 research 0063 | E33273 ⇒ E15535 | (0,1,0) | 0 | 2 |
| Stage 2 research 0064 | E33273 ⇒ E34778 | (0,0,1) | 0 | 1/2 |
| Research-hard 0043 | E20911 ⇒ E20034 | (1,0,0) | 1 | 0 |
| Research-hard 0100 | E25087 ⇒ E4916 | (0,1,0) | 0 | −1 |

[Exact questions](problems.jsonl) · [Lean proofs](certificates) · [Judge outputs](receipts) · [Replay script](replay.py)

## The countermodel

Bruno Le Floch gave the following operation on rational numbers on 9 November 2025 in the Equational Theories Project discussion. We use his operation for E13102 and E25087, and its opposite (reversing the two inputs) for E33273 and E20911. Our contribution here is to match the model to the specified implication questions, derive the exact target failures and provide certificates in the organizer's format. [Le Floch's construction and original argument](https://leanprover-community.github.io/archive/stream/458659-Equational/topic/Some.20results.20from.20order.205.html)

$$
f(x,y)=\begin{cases}
(y-x)/2 & 0\leq y\leq x,\\
y-x/2 & y\leq 0\leq x,\\
y-x & \text{otherwise}.
\end{cases}
$$

The two branches agree where they overlap. Define $B(x)$ to be $-x$ for $x\leq0$ and $-x/2$ otherwise. Define $Q(x)$ to be $-2x$ for $x\leq0$ and $-x$ otherwise. Direct rational case analysis gives

$$
f(y,f(x,y))=B(x),\qquad
f(y,f(x,f(x,y)))=Q(x),\qquad B(Q(x))=x.
$$

These are Le Floch's identities. They establish E13102, since its right side is the composition $B(Q(x))$. Also $f(z,z)=0$ and $f(t,0)=B(t)$, so the right side of E25087 is again $B(Q(x))$. Reversing the operation gives the two dual identities with the appropriate variable renaming. Each row in the table supplies a rational assignment violating the proposed conclusion while the corresponding hypothesis holds for **every** triple of rationals. Thus each counterexample settles the whole implication over magmas of unrestricted size. Questions about the existence of finite models are separate.

For instance, Research 0034 asks about E12294 with right side $f(y,f(f(f(z,y),x),f(x,y)))$. At $(x,y,z)=(0,0,1)$, the intermediate values $f(1,0)=-1/2$, $f(-1/2,0)=1/2$, $f(0,0)=0$, $f(1/2,0)=-1/4$ and $f(0,-1/4)=-1/4$ give a different value from $x=0$.

## Reproduce the judge results

The evaluator is pinned to commit `817a4653bf762584931d49c6714c9fcfab7df66a`, Lean 4.33.1 and Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`. Use the official setup instructions in the judge checkout. From that checkout with its environment activated, run the following, replacing `/path/to/certificates-directory` with the directory containing this README.

```sh
git checkout 817a4653bf762584931d49c6714c9fcfab7df66a
bash scripts/setup.sh
source .env.judge
python -m pip install openai
python /path/to/certificates-directory/replay.py "$PWD" --receipts /tmp/sair-receipts
```

The Python client dependency is imported by the upstream controller. The replay calls its own problem translation and proof-policy code and runs the local Lean judge. It sends no model requests. The recorded axiom reports contain only `Classical.choice`, `Quot.sound` and `propext`. Artifact paths inside saved receipts identify the original local run and change with the environment. [File hashes and original dataset provenance](provenance.json)
