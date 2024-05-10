"""
The upper y-bound of a sideways area equal to a definite integral.

Solve for d in the equation where the integral of f^-1 from f(a) to d is set equal to the
integral of f from a to b.

With F an antiderivative of f and H(x) = xf(x) - F(x), the answer is d = f(q), where q satisfies
H(q) = H(a) + F(b) - F(a). H is strictly increasing on [0, oo), so bisection finds q.
"""

import numpy as np

def bisect(increasing, target, lo, hi, steps=100):
    lo, hi = np.full(np.shape(target), lo, float), np.full(np.shape(target), hi, float)
    for _ in range(steps):
        mid = (lo + hi) / 2
        low = increasing(mid) < target
        lo, hi = np.where(low, mid, lo), np.where(low, hi, mid)
    return (lo + hi) / 2

def solve_q(f, F, a, b, limit=1e6):
    H = lambda x: x * f(x) - F(x)
    target = H(a) + F(b) - F(a)
    hi = max(b, 1.0)
    while H(hi) < target:
        hi *= 2
        if hi > limit:
            raise ValueError("H never reaches the required value, so no such d exists")
    return float(bisect(H, target, a, hi))

def solve_d(f, F, a, b):
    return float(f(solve_q(f, F, a, b)))

def midpoint(g, lo, hi, m=20000):
    h = (hi - lo) / m
    return float(h * np.sum(g(lo + h * (np.arange(m) + 0.5))))

def area_x(f, a, b):
    return midpoint(f, a, b)

def area_y(f, c, d, lo, hi):
    return midpoint(lambda y: bisect(f, y, lo, hi, steps=60), c, d)
