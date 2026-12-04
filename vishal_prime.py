#!/usr/bin/env python3
"""
Vishal Prime Function: numerators V(n) of the strip-folding recursion.

    B_0 = 2,   A_n = q^(-n),   B_n = (A_n + B_(n-1)) / p,   V(n) = (p*q)^n * B_n

Closed form:  V(n) = 2 q^n + (q^n - p^n)/(q - p),   V(n) = q V(n-1) + p^(n-1).

Usage:
    python3 vishal_prime.py figures [--N 3000]   # counts for (2,3), (2,5), (5,2), (3,2) + figures
    python3 vishal_prime.py survey [--N 1000 --max 16]  # all unobstructed coprime pairs 2 <= p,q <= max (resumable)
    python3 vishal_prime.py strips               # V(n) mod n, V(n) mod p_n, pseudoprimes (Section 4)
    python3 vishal_prime.py covers               # finite covering sets for low-yield pairs (Section 3.2)
    python3 vishal_prime.py heuristic            # joint sieve vs product constant, algebraic factorisations (Section 3.3)
    python3 vishal_prime.py mplace               # m = 2, 3, 4 place-holders (Section 2.3)
"""
import json, math
from fractions import Fraction

try:
    from gmpy2 import mpz, is_prime as _gmp_is_prime
    def is_probable_prime(m): return m > 1 and _gmp_is_prime(mpz(m), 25)
except ImportError:                                  # slower fallback (BPSW)
    from sympy import isprime
    def is_probable_prime(m): return m > 1 and isprime(m)

# ---------------------------------------------------------------- the function
def fold_positions(p, q, N):
    """Exact B_n by simulating the folding rule (used only as a cross-check)."""
    B, out = Fraction(2), []
    for n in range(1, N + 1):
        B = (Fraction(1, q**n) + B) / p
        out.append(B)
    return out

def V(n, p, q):
    """Numerator after n folds (closed form).  Needs p != q."""
    return 2 * q**n + (q**n - p**n) // (q - p)

def V_rec(n, p, q):
    v = 2
    for k in range(1, n + 1):
        v = q * v + p**(k - 1)
    return v

def prime_ns(p, q, N, start=0):
    return [n for n in range(start, N + 1) if is_probable_prime(V(n, p, q))]

def prime_ns_cached(p, q, N, path="search_cache.json"):
    """Like prime_ns but resumable: stores, per (p,q), the last n searched and the hits."""
    import os
    cache = json.load(open(path)) if os.path.exists(path) else {}
    key = f"{p},{q}"
    ent = cache.get(key, {"last": -1, "ns": []})
    if ent["last"] < N:
        ent["ns"] += prime_ns(p, q, N, start=ent["last"] + 1)
        ent["last"] = N
        cache[key] = ent
        json.dump(cache, open(path, "w"))
    return [n for n in ent["ns"] if n <= N]

# ------------------------------------------------- small-prime (sieve) structure
def density_of_divisible(p, q, ell):
    """Density of n with ell | V(n), over the eventual period; also the period."""
    a, b = 2 % ell, V(1, p, q) % ell                 # (V(0), V(1)) mod ell
    s, t = (p + q) % ell, (p * q) % ell
    seen, hist, i = {}, [], 0
    while (a, b) not in seen:
        seen[(a, b)] = i; hist.append(a)
        a, b = b, (s * b - t * a) % ell; i += 1
    start = seen[(a, b)]
    cyc = hist[start:]
    return sum(1 for x in cyc if x == 0) / len(cyc), len(cyc)

def primes_upto(L):
    sieve = bytearray([1]) * (L + 1); sieve[0:2] = b"\x00\x00"
    for i in range(2, int(L**0.5) + 1):
        if sieve[i]: sieve[i*i::i] = bytearray(len(sieve[i*i::i]))
    return [i for i in range(L + 1) if sieve[i]]

def local_factor(p, q, L=5000):
    C = 1.0
    for ell in primes_upto(L):
        d, _ = density_of_divisible(p, q, ell)
        C *= (1 - d) / (1 - 1 / ell)
    return C

def expected_count(p, q, N, C):
    """Heuristic E[#{0<=n<=N : V(n) prime}] = [V(0)=2 prime] + sum C/ln V(n)."""
    return 1 + sum(C / math.log(V(n, p, q)) for n in range(1, N + 1))

def _is_kth_power(x, k):
    """True if the integer x is a k-th power of an integer (negative x allowed for odd k)."""
    if x < 0:
        return k % 2 == 1 and _is_kth_power(-x, k)
    lo, hi = 0, 1 << (x.bit_length() // k + 1)          # binary search for the integer k-th root
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if mid**k <= x: lo = mid
        else: hi = mid - 1
    return lo**k == x

def algebraic_classes(p, q, kmax=5):
    """Residue classes of n in which V(n) has an algebraic (difference/sum of k-th powers) factorisation.

    (q - p) V(n) = c q^n - p^n with c = 2q - 2p + 1.  If p = s^k and c q^n = +-t^k, the right-hand side is
    t^k - s^(kn) (or a sum of two k-th powers for odd k) and factors.  Returns {k: [residues of n mod k]}."""
    c, out = 2 * q - 2 * p + 1, {}
    for k in range(2, kmax + 1):
        if not _is_kth_power(p, k):
            continue
        cls = [r for r in range(k) if _is_kth_power(c * q**(r + k), k)]
        if cls:
            out[k] = cls
    return out

def pi_counts(N):
    P = set(primes_upto(N)); c, out = 0, []
    for n in range(N + 1):
        c += n in P; out.append(c)
    return out

def running_count(ns, N):
    S, c, out = set(ns), 0, []
    for n in range(N + 1):
        c += n in S; out.append(c)
    return out


# OEIS A095906 ("Numbers n such that 3^n - 2^(n-1) is prime"), complete to 2*10^5; entry retrieved 10 Nov 2026.
# Index k there corresponds to n = k - 1 here, since V(n) = 3^(n+1) - 2^n.
A095906 = [1,2,3,4,5,9,10,11,12,16,29,34,41,61,73,186,191,241,282,1075,1404,1991,2116,3399,3935,4924,5353,
           7660,8645,11832,16029,17370,19182,22386,27295,30570,41125,61498,64786,72820,90221,122506,
           132570,142249,179489,181378]

def expected_count_23(N, C):
    """Heuristic E[#{0<=n<=N: V(n) prime}] for (p,q)=(2,3); uses ln V(n) = (n+1) ln 3 + ln(1 - (2/3)^n / 3)."""
    s, l3 = 1.0, math.log(3)
    for n in range(1, N + 1):
        s += C / ((n + 1) * l3 + math.log1p(-(2 / 3) ** n / 3))
    return s

def cmd_strips():
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({"svg.fonttype": "path", "font.size": 9})
    P = primes_upto(130000)
    def Vmod(n):                      # V(n) mod n for (p,q) = (2,3), using V(n) = 3 * 3^n - 2^n
        return (3 * pow(3, n, n) - pow(2, n, n)) % n if n > 1 else 0
    # sanity: closed form 3*3^n - 2^n
    assert all(Vmod(n) == V(n, 2, 3) % n for n in range(2, 300))
    # (a) Fermat-type congruence V(k*l) = V(k) mod l, l prime not dividing q-p
    bad = 0
    for p in range(2, 10):
        for q in range(2, 10):
            if p == q: continue
            for l in primes_upto(200):
                if (q - p) % l == 0: continue
                for k in range(0, 7):
                    bad += (V(k * l, p, q) - V(k, p, q)) % l != 0
    print("violations of V(kl) = V(k) mod l:", bad)
    # (b) V-pseudoprimes: composite n with V(n) = 7 (mod n)
    LIM = 2_000_000
    psp = [n for n in range(4, LIM + 1) if (3 * pow(3, n, n) - pow(2, n, n) - 7) % n == 0 and not is_probable_prime(n)]
    print("composite n <=", LIM, "with V(n) = 7 mod n:", len(psp), "; <= 1e6:", sum(1 for n in psp if n <= 10**6), "; first:", psp[:20])
    # (b') comparison tests below 1e6 (a fair comparison uses the same two exponentiations, bases 2 and 3)
    M6 = 10**6
    isprime6 = bytearray(M6 + 1)
    for l in primes_upto(M6): isprime6[l] = 1
    base2 = sum(1 for n in range(3, M6, 2) if not isprime6[n] and pow(2, n - 1, n) == 1)
    base23 = sum(1 for n in range(4, M6) if not isprime6[n] and pow(2, n, n) == 2 % n and pow(3, n, n) == 3 % n)
    def is_carmichael(n):
        if n % 2 == 0 or isprime6[n]: return False
        fs, m, d = [], n, 3
        while d * d <= m:
            if m % d == 0:
                m //= d
                if m % d == 0: return False
                fs.append(d)
            d += 2
        if m > 1: fs.append(m)
        return len(fs) >= 3 and all((n - 1) % (f - 1) == 0 for f in fs)
    carm = [n for n in range(3, M6, 2) if is_carmichael(n)]
    psp6 = [n for n in psp if n < M6]
    print("below 1e6: V-psp %d (%d even); odd base-2 Fermat psp %d; composite n with 2^n=2 and 3^n=3 mod n: %d"
          % (len(psp6), sum(1 for n in psp6 if n % 2 == 0), base2, base23))
    print("Carmichael numbers below 1e6: %d, all V-psp: %s; below 2e5: %d" % (len(carm), set(carm) <= set(psp), sum(1 for n in carm if n < 2 * 10**5)))
    # (c) strips: counts of n <= 1e5 with V(n) mod n = V(k), versus n = k*l
    Nmax = 100000
    rows = []
    for k in range(1, 10):
        vk = V(k, 2, 3)
        explained = [l for l in P if k * l <= Nmax and k * l > vk and l > 3 and (V(k * l, 2, 3) - vk) % (k * l) == 0 and k % l != 0]
        rows.append((k, vk, len(explained)))
    # exact counts of n with residue == V(k) (n > V(k) so that the residue is V(k) itself)
    obs = {k: sum(1 for n in range(max(2, V(k, 2, 3) + 1), Nmax + 1) if Vmod(n) == V(k, 2, 3)) for k in range(1, 10)}
    print("k, V(k), observed n<=1e5 on the line y=V(k) (n>V(k)), n=k*l explained")
    for k, vk, ex in rows: print(k, vk, obs[k], ex)
    # (d) V(n) mod p_n: uniformity
    N = 10000
    rs = sorted((3 * pow(3, n, P[n - 1]) - pow(2, n, P[n - 1])) % P[n - 1] / P[n - 1] for n in range(1, N + 1))
    ks = max(max((i + 1) / N - r, r - i / N) for i, r in enumerate(rs))
    print("V(n) mod p_n / p_n: mean %.4f, KS %.4f (5%% level %.4f)" % (sum(rs) / N, ks, 1.36 / math.sqrt(N)))
    json.dump(dict(psp=psp, lines={k: dict(Vk=vk, observed=obs[k], explained=ex) for k, vk, ex in rows}, ks=ks,
                   compare_below_1e6=dict(V_psp=len(psp6), V_psp_even=sum(1 for n in psp6 if n % 2 == 0),
                                          base2_odd=base2, bases_2_and_3=base23, carmichael=len(carm))),
              open("strips.json", "w"))
    # figure: n <= 1000
    M = 1000
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.6, 3.0))
    ns = list(range(2, M + 1)); isp = [is_probable_prime(n) for n in ns]
    r1 = [(3 * pow(3, n, n) - pow(2, n, n)) % n for n in ns]
    a1.scatter([n for n, f in zip(ns, isp) if not f], [r for r, f in zip(r1, isp) if not f], s=3, color="0.55", linewidths=0, label="n composite")
    a1.scatter([n for n, f in zip(ns, isp) if f], [r for r, f in zip(r1, isp) if f], s=3, color="C1", linewidths=0, label="n prime")
    a1.set_xlabel(r"$n$"); a1.set_ylabel(r"$V(n)$ mod $n$"); a1.grid(alpha=.3); a1.legend(frameon=False, fontsize=8, markerscale=2.5, loc="upper left")
    r2 = [(3 * pow(3, n, P[n - 1]) - pow(2, n, P[n - 1])) % P[n - 1] for n in ns]
    a2.scatter(ns, r2, s=3, color="C0", linewidths=0)
    a2.set_xlabel(r"$n$"); a2.set_ylabel(r"$V(n)$ mod $p_n$"); a2.grid(alpha=.3)
    fig.tight_layout(); fig.savefig("figs/fig_strips.png", dpi=220); plt.close(fig)

def cmd_covers():
    """Greedy search for finite covering sets among low-yield pairs of the survey; writes covers.json.

    A cover found on 2 <= n < LIM is then proved for all n >= 2: V(n) mod l is eventually periodic, so it suffices
    to check one full common period (the lcm of the periods) beyond the longest pre-period."""
    PR = primes_upto(400)
    def res_mod(p, q, l, L):
        out, pw = [2 % l], 1
        for n in range(1, L + 1):
            out.append((q * out[-1] + pw) % l); pw = (pw * p) % l
        return out
    def period(p, q, l):                       # (pre-period, period) of V(n) mod l, via the pair (V(n), p^n) mod l
        seen, i, v, pw = {}, 0, 2 % l, 1
        while (v, pw) not in seen:
            seen[(v, pw)] = i
            v, pw, i = (q * v + pw) % l, (pw * p) % l, i + 1
        return seen[(v, pw)], i - seen[(v, pw)]
    db = json.load(open("survey1000.json")) if __import__("os").path.exists("survey1000.json") else {}
    out = {}
    for key, r in db.items():
        if r["obs"] > 6: continue
        p, q = r["p"], r["q"]; LIM = 1500
        res = {l: res_mod(p, q, l, LIM) for l in PR}
        unc, chosen = set(range(2, LIM)), []
        while unc and len(chosen) < 8:
            best = max(PR, key=lambda l: sum(1 for n in unc if res[l][n] == 0))
            gain = {n for n in unc if res[best][n] == 0}
            if not gain: break
            chosen.append(best); unc -= gain
        if unc: continue
        chosen = sorted(chosen)
        pp = [period(p, q, l) for l in chosen]
        pre, lcm = max(a for a, _ in pp), math.lcm(*(b for _, b in pp))
        top = max(2, pre) + lcm
        vals = {l: res_mod(p, q, l, top) for l in chosen}
        proof_ok = all(any(vals[l][n] == 0 for l in chosen) for n in range(max(2, pre), top))
        print((p, q), "covered by", chosen, "periods", [b for _, b in pp], "proof", proof_ok)
        out[key] = dict(primes=chosen, periods=[b for _, b in pp], pre=pre, lcm=lcm, proof_ok=proof_ok)
    json.dump(out, open("covers.json", "w"))

def _mat(fs):
    m = len(fs); D = math.prod(fs)
    return [[(D // math.prod(fs[j:i + 1]) if j <= i else 0) for j in range(m)] for i in range(m)], D

def _sieve_constant_m(fs, x0, L):
    """Product over primes l <= L of (1 - delta_l)/(1 - 1/l) for the m-marker numerators V_m(n) = e_m^T A^n x(0)."""
    A, D = _mat(fs); m = len(fs); C = 1.0
    for l in primes_upto(L):
        Al = [[a % l for a in row] for row in A]
        v = tuple(x % l for x in x0); seen, hist, i = {}, [], 0
        while v not in seen:
            seen[v] = i; hist.append(v[-1])
            v = tuple(sum(Al[r][c] * v[c] for c in range(m)) % l for r in range(m)); i += 1
        cyc = hist[seen[v]:]
        C *= (1 - sum(1 for z in cyc if z == 0) / len(cyc)) / (1 - 1 / l)
    return C

def _vseq_m(fs, x0, N):
    A, D = _mat(fs); m = len(fs); v = list(x0); out = [v[-1]]
    for _ in range(N):
        v = [sum(A[r][c] * v[c] for c in range(m)) for r in range(m)]; out.append(v[-1])
    return out

def cmd_mplace():
    """m = 2, 3, 4 markers (Section 2.3): exactness of the recurrence, pairwise-coprime scan of the sieve constant."""
    import itertools, random, statistics as st
    random.seed(1)
    def sim(fs, x0, N):                                   # exact simulation of x_i' = (x_{i-1}' + x_i) / f_i
        x, out = [Fraction(v) for v in x0], []
        for n in range(1, N + 1):
            new, prev = [], Fraction(0)
            for i in range(len(fs)):
                cur = (prev + x[i]) / fs[i]; new.append(cur); prev = cur
            x = new; out.append(x[-1])
        return out
    for fs in [(3, 2), (2, 3, 5), (4, 3, 7), (5, 2, 3, 7)]:
        x0 = list(range(1, len(fs) + 1)); D = math.prod(fs); v = _vseq_m(fs, x0, 10); sm = sim(fs, x0, 10)
        assert all(Fraction(v[n]) == sm[n - 1] * D**n for n in range(1, 11))
    # nilpotent obstruction: a prime dividing two of the f_i divides V_m(n) for all n >= m
    for fs in [(6, 4, 5), (2, 3, 6), (9, 3, 5, 7)]:
        v = _vseq_m(fs, list(range(1, len(fs) + 1)), 30)
        l = next(l for l in primes_upto(50) if sum(1 for f in fs if f % l == 0) >= 2)
        assert all(v[n] % l == 0 for n in range(len(fs), 31))
    cfg = {2: dict(rng=range(2, 21), starts=list(itertools.product(range(1, 5), repeat=2))),
           3: dict(rng=range(2, 21), starts=list(itertools.product(range(1, 5), repeat=3))),
           4: dict(rng=range(2, 15), starts=[tuple(random.randint(1, 5) for _ in range(4)) for _ in range(12)])}
    res = {}
    for m in (2, 3, 4):
        rows = []
        for fs in itertools.product(cfg[m]["rng"], repeat=m):
            if len(set(fs)) < m or not all(math.gcd(a, b) == 1 for a, b in itertools.combinations(fs, 2)): continue
            b = max(math.prod(fs) // f for f in fs)
            for x0 in cfg[m]["starts"]:
                C = _sieve_constant_m(fs, x0, 60 if m < 4 else 40)
                rows.append((C / math.log(b), C, b, fs, x0))
        rows.sort(reverse=True); res[m] = rows
        print("m=%d: sets %d; share with C=0 %.2f; smallest base %d; largest C %.2f; best kappa %.2f at f=%s, x0=%s"
              % (m, len(rows), sum(1 for r in rows if r[1] == 0) / len(rows), min(r[2] for r in rows), max(r[1] for r in rows), rows[0][0], rows[0][3], rows[0][4]))
    for m in (2, 3):                                     # calibration of the prediction against actual yields (n <= 300)
        for kappa, C, b, fs, x0 in res[m][:4]:
            vals = _vseq_m(fs, x0, 300)
            obs = sum(1 for n in range(1, 301) if vals[n] > 1 and is_probable_prime(vals[n]))
            pred = sum(C / math.log(vals[n]) for n in range(1, 301) if vals[n] > 1)
            print("  m=%d" % m, fs, x0, "C=%.2f base=%d observed %d predicted %.1f" % (C, b, obs, pred))
    json.dump({str(m): [[k, C, b, list(fs), list(x0)] for k, C, b, fs, x0 in res[m]] for m in res}, open("mstudy2.json", "w"))

# ------------------------------------------------------------- Miller's test (conditional on GRH)
def _strong_witness(N, a):
    """True if a is a Miller (strong) witness for the compositeness of the odd number N."""
    from gmpy2 import mpz, powmod
    N = mpz(N); d, s = N - 1, 0
    while d % 2 == 0: d //= 2; s += 1
    x = powmod(a, d, N)
    if x == 1 or x == N - 1: return False
    for _ in range(s - 1):
        x = x * x % N
        if x == N - 1: return False
    return True

def _miller_chunk(args):
    N, bases = args
    return [a for a in bases if math.gcd(a, N) > 1 or _strong_witness(N, a)]

def cmd_miller(max_n, workers, path="miller_cache.json"):
    """Miller's deterministic test for the prime values V(n), (p,q) = (2,3), n <= max_n.

    Bach (1990): under GRH for Dirichlet L-functions, for odd composite N every proper subgroup of (Z/N)^*
    omits some a < 2 (ln N)^2.  The strong liars of a composite N lie in a proper subgroup, and the least
    integer outside a subgroup is prime (or shares a factor with N), so it suffices to test the PRIME bases
    a <= min(2 (ln N)^2, N - 1).  If none is a witness, N is prime (assuming GRH).  Resumable."""
    import os
    from multiprocessing import Pool
    cache = json.load(open(path)) if os.path.exists(path) else {}
    ns = [k - 1 for k in A095906 if 1 <= k - 1 <= max_n]          # n = 0 gives V(0) = 2
    for n in ns:
        N = V(n, 2, 3); key = str(n)
        B = min(N - 1, int(2 * math.log(N) ** 2))
        ent = cache.get(key, dict(bits=N.bit_length(), bound=B, checked_to=1, witnesses=[], done=False))
        if ent["done"]:
            continue
        bases = [l for l in primes_upto(B) if l > ent["checked_to"]]
        chunk = max(1, min(2000, len(bases) // (workers * 8) or 1))
        jobs = [(N, bases[i:i + chunk]) for i in range(0, len(bases), chunk)]
        t0 = __import__("time").time()
        with Pool(workers) as pool:
            for (_, bs), wit in zip(jobs, pool.imap(_miller_chunk, jobs)):
                ent["witnesses"] += wit; ent["checked_to"] = bs[-1]
                if wit: break                                              # composite: stop early
                if __import__("time").time() - t0 > 60:                   # checkpoint every minute
                    cache[key] = ent; json.dump(cache, open(path, "w"), indent=1); t0 = __import__("time").time()
        ent["done"] = True; cache[key] = ent
        json.dump(cache, open(path, "w"), indent=1)
        print("n=%d: %d bits, prime bases <= %d tested, witnesses: %s -> %s"
              % (n, ent["bits"], B, ent["witnesses"] or "none", "COMPOSITE" if ent["witnesses"] else "prime (GRH)"), flush=True)

def cmd_figures(N):
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    matplotlib.rcParams.update({"svg.fonttype": "path", "font.size": 9})
    import os; os.makedirs("figs", exist_ok=True)
    res = {}
    # sanity checks
    assert all(V(n, 2, 3) == 3**(n + 1) - 2**n for n in range(0, 300))
    assert all(V(n, p, q) == V_rec(n, p, q) for p in range(1, 7) for q in range(1, 7) if p != q for n in range(15))
    assert all(Fraction(V(n, 2, 3), 6**n) == b for n, b in enumerate(fold_positions(2, 3, 12), 1))
    # Collatz-type affine map: V(n) = p^n T^n(2), T(x) = (q x + 1)/p
    for (p, q) in [(2, 3), (3, 2), (2, 5), (5, 2), (3, 7), (4, 9)]:
        x = Fraction(2)
        for n in range(1, 13):
            x = (q * x + 1) / p
            assert x * p**n == V(n, p, q)

    ns23 = prime_ns_cached(2, 3, N)
    oeis_n = [k - 1 for k in A095906]
    assert ns23 == [n for n in oeis_n if n <= N], "search disagrees with OEIS A095906"
    # second, independent test for n <= 350: sympy's BPSW test against GMP's Miller-Rabin
    try:
        from sympy import isprime as bpsw
        assert ns23[:19] == [n for n in range(351) if bpsw(V(n, 2, 3))], "BPSW and Miller-Rabin disagree"
    except ImportError:
        print("sympy not available: second primality test skipped")
    ns_full = oeis_n                                   # complete for n <= 199999 (OEIS)
    C23 = local_factor(2, 3)
    ks = (100, 350, 1000, 3000, 10000, 100000, 199999)
    res["23"] = dict(N=N, ns=ns23, ns_full=ns_full, C=C23,
        actual={str(k): sum(1 for n in ns_full if n <= k) for k in ks},
        expected={str(k): expected_count_23(k, C23) for k in ks})
    for (p, q, M) in [(2, 5, 350), (5, 2, 100), (3, 2, 350)]:
        ns = prime_ns(p, q, M); C = local_factor(p, q)
        res[f"{p}{q}_{M}"] = dict(ns=ns, C=C, actual=len(ns), expected=expected_count(p, q, M, C))
    tab = {}
    for ell in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]:
        d, per = density_of_divisible(2, 3, ell)
        zs = [n for n in range(1, per * 3 + 8) if V(n, 2, 3) % ell == 0][:6]
        tab[ell] = dict(density=d, period=per, first_n=zs)
    res["small_primes_23"] = tab
    json.dump(res, open("results.json", "w"), indent=1)

    def heur_curve(p, q, M, C):
        ys, acc = [], 1
        for n in range(M + 1):
            if n >= 1: acc += C / math.log(V(n, p, q))
            ys.append(acc)
        return ys

    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.6, 3.0))
    M = 350; xs = list(range(M + 1))
    a1.step(xs, pi_counts(M), where="post", lw=1.2, label=r"$\pi(N)$")
    a1.step(xs, running_count(ns23, M), where="post", lw=1.4, color="C1", label=r"$V(n)$ prime, $n\leq N$")
    a1.plot(xs, heur_curve(2, 3, M, C23), "k--", lw=1, label="heuristic")
    a1.set_xlabel(r"$N$"); a1.set_ylabel("count"); a1.grid(alpha=.3); a1.legend(frameon=False, loc="upper left", fontsize=8)
    NN = 199999
    xs2 = list(range(1, NN + 1)); rc = running_count(ns_full, NN)
    cum, acc = [], 1.0
    for n in range(0, NN + 1):
        if n >= 1: acc += C23 / ((n + 1) * math.log(3) + math.log1p(-(2 / 3) ** n / 3))
        cum.append(acc)
    a2.step(xs2, rc[1:], where="post", lw=1.4, color="C1", label=r"$V(n)$ prime, $n\leq N$")
    a2.plot(xs2, cum[1:], "k--", lw=1, label="heuristic")
    a2.set_xscale("log"); a2.set_xlabel(r"$N$ (log scale)"); a2.grid(alpha=.3, which="major"); a2.legend(frameon=False, loc="upper left", fontsize=8)
    fig.tight_layout(); fig.savefig("figs/fig_counts_23.svg"); plt.close(fig)

    fig, axs = plt.subplots(1, 2, figsize=(6.6, 2.8))
    for ax, (p, q, M) in zip(axs, [(2, 5, 350), (5, 2, 100)]):
        ns = prime_ns(p, q, M); xs = list(range(M + 1))
        ax.step(xs, pi_counts(M), where="post", lw=1.2, label=r"$\pi(N)$")
        ax.step(xs, running_count(ns, M), where="post", lw=1.4, color="C1", label=r"$V(n)$ prime, $n\leq N$")
        C = local_factor(p, q)
        if C > 0: ax.plot(xs, heur_curve(p, q, M, C), "k--", lw=1, label="heuristic")
        ax.set_title(rf"$(p,q)=({p},{q})$"); ax.set_xlabel(r"$N$"); ax.grid(alpha=.3)
        ax.legend(frameon=False, loc="upper left", fontsize=8)
    axs[0].set_ylabel("count"); fig.tight_layout(); fig.savefig("figs/fig_counts_other.svg"); plt.close(fig)
    print(json.dumps({k: v for k, v in res.items() if k != "small_primes_23"}))

def cmd_survey(N, mx):
    """Survey of all coprime pairs 2 <= p, q <= mx with gcd(p, 2q+1) = 1 (Section 3.4). Resumable: survey1000.json."""
    import os, statistics as st
    path = "survey1000.json"
    db = json.load(open(path)) if os.path.exists(path) else {}
    for p in range(2, mx + 1):
        for q in range(2, mx + 1):
            if p == q or math.gcd(p, q) > 1 or math.gcd(p, 2 * q + 1) > 1: continue
            key = f"{p},{q}"
            if key in db: continue
            ns = prime_ns(p, q, N); C = local_factor(p, q, 5000)
            db[key] = dict(p=p, q=q, C=C, obs=len(ns), exp=expected_count(p, q, N, C), ns=ns)
    json.dump(db, open(path, "w"))
    rows = list(db.values())
    for r in rows: r["z"] = (r["obs"] - r["exp"]) / math.sqrt(r["exp"])
    covered = {(5, 13), (11, 3), (11, 7), (11, 13), (13, 7)}          # Proposition 5
    un = [r for r in rows if (r["p"], r["q"]) not in covered]
    zs = [r["z"] for r in un]
    print("pairs", len(rows), "; excluding the 5 covered pairs:", len(un))
    print("sum expected %.1f, sum observed %d, z mean %.2f, z sd %.2f" % (sum(r["exp"] for r in un), sum(r["obs"] for r in un), st.mean(zs), st.pstdev(zs)))
    alg = {(r["p"], r["q"]): algebraic_classes(r["p"], r["q"]) for r in un}
    alg = {k: v for k, v in alg.items() if v}
    print("pairs with algebraic factorisations in some class of n:", alg)
    un2 = [r for r in un if (r["p"], r["q"]) not in alg]; zs2 = [r["z"] for r in un2]
    print("excluding these too: %d pairs, sum expected %.1f, sum observed %d, z mean %.2f, z sd %.2f, corr %.2f"
          % (len(un2), sum(r["exp"] for r in un2), sum(r["obs"] for r in un2), st.mean(zs2), st.pstdev(zs2),
             st.correlation([r["exp"] for r in un2], [r["obs"] for r in un2])))
    print("all 94: corr %.2f" % st.correlation([r["exp"] for r in un], [r["obs"] for r in un]))
    print("pair, observed, heuristic, z, C")
    for r in sorted(rows, key=lambda r: -r["obs"])[:8]: print((r["p"], r["q"]), r["obs"], round(r["exp"], 1), round(r["z"], 1), round(r["C"], 2))
    r23 = db["2,3"]; print("(2,3): z = %.2f, rank from below: %d of %d" % (r23["z"], sorted(zs).index(r23["z"]) + 1, len(zs)))
    print("largest C/ln max(p,q):", sorted(((r["C"] / math.log(max(r["p"], r["q"])), r["p"], r["q"]) for r in rows), reverse=True)[:2])

def joint_sieve(a, b, N, L):
    """For W(n) = a 3^n - b 2^n (n = 1..N), compare the product constant prod_l (1-delta_l)/(1-1/l) with the
    joint constant  (share of n <= N with no prime factor l <= L) * prod_l (1-1/l)^(-1),  and the expected
    numbers of primes in n0 < n <= N1 under both.  Uses only n with W(n) > L^2, so that a prime value is
    never removed by the sieve and the conditional probability is below 1."""
    ps = primes_upto(L); mert = 1.0; Cp = 1.0
    alive = bytearray([1]) * (N + 1); alive[0] = 0
    for l in ps:
        mert /= 1 - 1 / l
        x, y, hit = a % l, b % l, bytearray(N + 1)
        for n in range(1, N + 1):
            x, y = x * 3 % l, y * 2 % l
            if x == y: hit[n] = 1; alive[n] = 0
        per = l * (l - 1)                      # a multiple of the period of (3^n, 2^n) mod l
        start = 2 * per                        # well beyond any pre-period
        x, y, cnt = a * pow(3, start, l) % l, b * pow(2, start, l) % l, 0
        for _ in range(per):
            x, y = x * 3 % l, y * 2 % l; cnt += x == y
        Cp *= (1 - cnt / per) / (1 - 1 / l)
    n_min = next(n for n in range(1, N + 1) if a * 3**n - b * 2**n > L * L)
    lnW = lambda n: math.log(a) + n * math.log(3) + math.log1p(-(b / a) * (2 / 3)**n)
    Cj = sum(alive[n_min:]) / (N + 1 - n_min) * mert
    def expected(n0, n1):
        return (sum(Cp / lnW(n) for n in range(n0 + 1, n1 + 1)),
                sum(mert * alive[n] / lnW(n) for n in range(n0 + 1, n1 + 1)))
    return Cp, Cj, n_min, expected

def cmd_heuristic():
    """Section 3.3: independence of the local factors, and algebraic factorisations in the survey."""
    L, N = 300, 199999
    Cp, Cj, n_min, E = joint_sieve(3, 1, N, L)            # (2,3): V(n) = 3^(n+1) - 2^n
    obs = [k - 1 for k in A095906]
    print("(2,3), primes l <= %d, n <= %d: product constant %.3f, joint constant %.3f (n >= %d)" % (L, N, Cp, Cj, n_min))
    for n0, n1 in [(350, 1000), (1000, 10000), (10000, N), (350, N)]:
        ep, ej = E(n0, n1)
        print("  primes in %d < n <= %d: product %.1f, joint %.1f, observed %d" % (n0, n1, ep, ej, sum(1 for n in obs if n0 < n <= n1)))
    Cp2, Cj2, _, _ = joint_sieve(5, 2, 100000, L)           # f = (3,2), x(0) = (2,3): W(n) = 5*3^n - 2^(n+1)
    print("start (2,3): W(n) = 5*3^n - 2^(n+1): product %.3f, joint %.3f" % (Cp2, Cj2))
    alg = {(p, q): algebraic_classes(p, q) for p in range(2, 17) for q in range(2, 17)
           if p != q and math.gcd(p, q) == 1 and math.gcd(p, 2 * q + 1) == 1}
    print("algebraic factorisations, 2 <= p, q <= 16:", {k: v for k, v in alg.items() if v})

if __name__ == "__main__":
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["figures", "survey", "strips", "covers", "heuristic", "mplace", "miller"])
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--N", type=int, default=None)
    ap.add_argument("--max", type=int, default=16)
    a = ap.parse_args()
    if a.cmd == "figures": cmd_figures(a.N or 3000)
    elif a.cmd == "survey": cmd_survey(a.N or 1000, a.max)
    elif a.cmd == "heuristic": cmd_heuristic()
    elif a.cmd == "miller": cmd_miller(a.N or 2115, a.workers)
    elif a.cmd == "strips": cmd_strips()
    elif a.cmd == "covers": cmd_covers()
    else: cmd_mplace()
