"""
Check the calculus of the proof and two closed forms.
"""

import sympy as sp

x, y = sp.symbols("x y", positive=True)
b, k = sp.symbols("b k", positive=True)

if __name__ == "__main__":
    F = sp.Function("F")
    f = F(x).diff(x)
    H = x * f - F(x)
    assert sp.simplify(H.diff(x) - x * f.diff(x)) == 0
    print("H'(x) = x f'(x) for every f")
    d = b**k * k ** (-k / (k + 1))
    left = sp.integrate(y ** (1 / k), (y, 0, d))
    right = sp.integrate(x**k, (x, 0, b))
    assert sp.simplify(sp.powsimp(sp.expand_power_base(left / right, force=True), force=True)) == 1
    print("f(x) = x^k on [0, b]:  d = b^k k^(-k/(k+1))")
    q = 1 + sp.LambertW((sp.exp(b) - 2) / sp.E)
    antiderivative = y * sp.log(y) - y
    area = antiderivative.subs(y, sp.exp(q)) - antiderivative.subs(y, 1)
    for value in (sp.Rational(1, 2), 1, 2, 3):
        assert abs(sp.N((area - (sp.exp(b) - 1)).subs(b, value), 30)) < 1e-25
    print("f(x) = e^x on [0, b]:  d = exp(1 + W((e^b - 2)/e))")
