"""
Solve for d in several examples and compare the two areas directly.
"""

import numpy as np
from sideways import area_x, area_y, solve_q

EXAMPLES = [
    ("x^2 on [1, 2]", lambda x: x**2, lambda x: x**3 / 3, 1, 2),
    ("x^3 on [0, 1.5]", lambda x: x**3, lambda x: x**4 / 4, 0, 1.5),
    ("x + 10 on [0, 1]", lambda x: x + 10, lambda x: x**2 / 2 + 10 * x, 0, 1),
    ("sqrt(x) on [1, 4]", np.sqrt, lambda x: 2 * x**1.5 / 3, 1, 4),
    ("e^x on [0, 1]", np.exp, np.exp, 0, 1),
]

if __name__ == "__main__":
    print(f"{'f':<20}{'c = f(a)':>10}{'d = f(q)':>10}{'f(b)':>10}{'x-axis area':>13}{'y-axis area':>13}")
    for name, f, F, a, b in EXAMPLES:
        q = solve_q(f, F, a, b)
        c, d = f(a), f(q)
        x_area, y_area = area_x(f, a, b), area_y(f, c, d, a, max(q, b) + 1)
        assert np.isclose(x_area, y_area, rtol=1e-6), name
        print(f"{name:<20}{c:>10.5f}{d:>10.5f}{f(b):>10.5f}{x_area:>13.6f}{y_area:>13.6f}")
    try:
        solve_q(lambda x: 1 - 1 / (1 + x) ** 2, lambda x: x + 1 / (1 + x), 0, 2)
    except ValueError as error:
        print(f"\n1 - 1/(1+x)^2 on [0, 2]: {error}")
    else:
        raise AssertionError("expected no solution")
