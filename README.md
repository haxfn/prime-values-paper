# Prime values of a strip-folding recursion

Paper and code by Vishal Paudel.

Folding a strip of length 2 repeatedly gives positions V(n)/(pq)^n with
V(n) = 2q^n + (q^n - p^n)/(q - p). For (p, q) = (2, 3) this is 3^(n+1) - 2^n.
The paper studies when V(n) is prime.

## Files

| File | Contents |
|---|---|
| `paper.typ`, `refs.bib` | Typst source of the paper |
| `paper.pdf` | Compiled paper |
| `vishal_prime.py` | Reproduces every table and figure |
| `search_cache.json` | Resumable prime search for (2,3), n <= 7254 |
| `results.json`, `survey1000.json`, `strips.json`, `covers.json`, `mstudy2.json` | Cached outputs of the script |
| `figs/` | Figures used in the paper |
| `submission_metadata.txt` | Title, abstract and classification for submission |

## Reproducing

```sh
pip install gmpy2 sympy matplotlib
python3 vishal_prime.py figures --N 7254   # Sections 3.1, 3.3; figures 2-3; results.json
python3 vishal_prime.py survey             # Section 3.4; survey1000.json
python3 vishal_prime.py covers             # Section 3.2; covers.json
python3 vishal_prime.py heuristic          # Remark 6 (joint sieve, algebraic factorisations)
python3 vishal_prime.py strips             # Section 4; figure 4; strips.json
python3 vishal_prime.py mplace             # Section 2.3; mstudy2.json
```

`mplace` and `heuristic` take a few minutes each. The others are fast because they reuse the cached files.

## Compiling the paper

```sh
typst compile paper.typ
```
