# Sideways Integral

A proof of the formula for the upper $`y`$-bound of a sideways area equal to a definite integral.

## Mathematics

Let $`f`$ be continuously differentiable and strictly increasing on an interval in $`[0, \infty)`$, with antiderivative $`F`$, and let $`H(x) = x f(x) - F(x)`$. Then

```math
\int_c^d f^{-1}(y) \, dy = \int_a^b f(x) \, dx
```

holds for

```math
c = f(a), \qquad
d = f(q), \qquad
\text{where } H(q) = H(a) + F(b) - F(a).
```

$`H`$ is strictly increasing, so there is at most one such $`d`$. It exists whenever $`H`$ gets large enough, which can require $`f`$ to be defined past $`b`$. For example, $`f(x) = x^2`$ on $`[1, 2]`$ has $`c = 1`$ and $`d = (9/2)^{2/3} \approx 2.726`$.

## Repository

1. `python --version` to confirm that [Python](https://www.python.org/) is installed, `tectonic --version` to confirm that [Tectonic](https://tectonic-typesetting.github.io/) is installed, `make --version` to confirm that [Make](https://www.gnu.org/software/make/) is installed, and `git --version` to confirm that [Git](https://git-scm.com/) is installed.
2. `git clone https://github.com/Zushah/SidewaysIntegral.git` to download the code.
3. `cd SidewaysIntegral` to enter the repo folder.
4. `python -m pip install numpy sympy` to install Numpy and Sympy.
5. `python python/verify_symbolic.py; python python/verify_numeric.py` (Windows) or `make python` (MacOS/Linux) to run the symbolic and numeric checks.
6. `tectonic latex/proof.tex` (Windows) or `make latex` (MacOS/Linux) to compile `./latex/proof.tex` into `./latex/proof.pdf`.
7. `make all` (MacOS/Linux) to run steps 5 and 6 together.

## License

[Apache 2.0](https://github.com/Zushah/SidewaysIntegral/blob/main/LICENSE.md) © 2024 [Zushah](https://github.com/Zushah).
