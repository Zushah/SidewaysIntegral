/-
Copyright 2024-2026 Zushah
Licensed under the Apache License, Version 2.0; see LICENSE.md.
-/
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts

/-!
# The sideways integral formula

Let `f` be a strictly increasing `C¹` function on an interval `D ⊆ [0, ∞)`, let `F` be an
antiderivative of `f`, and let `g` be the inverse of `f`. Put `H x = x * f x - F x`.

- `integral_inverse`: `∫ y in f p..f q, g y = H q - H p`.
- `H_strictMonoOn`: `H` is strictly increasing on `D`.
- `area_eq_iff`: with `c = f a` and `d = f q`, the area `∫ y in c..d, g y` between the curve and
  the `y`-axis equals the area `∫ x in a..b, f x` between the curve and the `x`-axis if and only
  if `H q = H a + (F b - F a)`.
- `existsUnique_d`: there is exactly one such `d`, provided `H` gets large enough on `D`.
-/

open Set MeasureTheory intervalIntegral

namespace SidewaysIntegral

/--
`H x = x f(x) - F(x)`.
-/
def H (f F : ℝ → ℝ) (x : ℝ) : ℝ := x * f x - F x

/--
The standing assumptions on `f`, its derivative `f'`, its antiderivative `F` and its inverse `g`,
all on an interval `D ⊆ [0, ∞)`.
-/
structure Setup (f f' F g : ℝ → ℝ) (D : Set ℝ) : Prop where
  interval : D.OrdConnected
  nonneg : ∀ x ∈ D, 0 ≤ x
  deriv_f : ∀ x ∈ D, HasDerivWithinAt f (f' x) D x
  cont_f' : ContinuousOn f' D
  strictMono : StrictMonoOn f D
  deriv_F : ∀ x ∈ D, HasDerivWithinAt F (f x) D x
  inverse : ∀ x ∈ D, g (f x) = x

namespace Setup

variable {f f' F g : ℝ → ℝ} {D : Set ℝ} {a b p q x : ℝ}

lemma cont_f (h : Setup f f' F g D) : ContinuousOn f D := fun x hx =>
  (h.deriv_f x hx).continuousWithinAt

lemma cont_F (h : Setup f f' F g D) : ContinuousOn F D := fun x hx =>
  (h.deriv_F x hx).continuousWithinAt

lemma cont_H (h : Setup f f' F g D) : ContinuousOn (H f F) D :=
  (continuousOn_id.mul h.cont_f).sub h.cont_F

lemma uIcc_subset (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D) : uIcc p q ⊆ D :=
  h.interval.uIcc_subset hp hq

/--
Points strictly between two points of `D` are interior points of `D`.
-/
lemma mem_nhds (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D)
    (hx : x ∈ Ioo (min p q) (max p q)) : D ∈ nhds x :=
  Filter.mem_of_superset (Ioo_mem_nhds hx.1 hx.2)
    (Ioo_subset_Icc_self.trans (h.uIcc_subset hp hq))

lemma mem (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D)
    (hx : x ∈ Ioo (min p q) (max p q)) : x ∈ D :=
  h.uIcc_subset hp hq (Ioo_subset_Icc_self hx)

/--
The ordinary integral of `f`, by the fundamental theorem of calculus.
-/
lemma integral_f (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D) :
    ∫ x in p..q, f x = F q - F p :=
  integral_eq_sub_of_hasDeriv_right (h.cont_F.mono (h.uIcc_subset hp hq))
    (fun x hx => ((h.deriv_F x (h.mem hp hq hx)).hasDerivAt
      (h.mem_nhds hp hq hx)).hasDerivWithinAt)
    (h.cont_f.mono (h.uIcc_subset hp hq)).intervalIntegrable

/--
`H' x = x f'(x)`, by the product rule.
-/
lemma hasDerivAt_H (h : Setup f f' F g D) (hx : x ∈ D) (hD : D ∈ nhds x) :
    HasDerivAt (H f F) (x * f' x) x := by
  have h1 := (hasDerivAt_id x).mul ((h.deriv_f x hx).hasDerivAt hD)
  have h2 := h1.sub ((h.deriv_F x hx).hasDerivAt hD)
  exact h2.congr_deriv (by simp only [id_eq]; ring)

/--
The inverse `g` is continuous on the image of a compact interval.
-/
lemma cont_g (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D) :
    ContinuousOn g (f '' uIcc p q) := by
  have hsub := h.uIcc_subset hp hq
  rw [continuousOn_iff_isClosed]
  intro t ht
  refine ⟨f '' (uIcc p q ∩ t), ?_, ?_⟩
  · exact ((isCompact_uIcc.inter_right ht).image_of_continuousOn
      (h.cont_f.mono (inter_subset_left.trans hsub))).isClosed
  · ext y
    constructor
    · rintro ⟨hy, x, hx, rfl⟩
      rw [mem_preimage, h.inverse x (hsub hx)] at hy
      exact ⟨⟨x, ⟨hx, hy⟩, rfl⟩, ⟨x, hx, rfl⟩⟩
    · rintro ⟨⟨x, ⟨hx, hxt⟩, rfl⟩, hy⟩
      refine ⟨?_, hy⟩
      rwa [mem_preimage, h.inverse x (hsub hx)]

/--
Substituting `y = f x` turns `∫ g(y) dy` into `∫ x f'(x) dx`, and `x f'(x)` is the derivative of
`H`.
-/
theorem integral_inverse (h : Setup f f' F g D) (hp : p ∈ D) (hq : q ∈ D) :
    ∫ y in f p..f q, g y = H f F q - H f F p := by
  have hsub := h.uIcc_subset hp hq
  calc ∫ y in f p..f q, g y
      = ∫ x in p..q, (g ∘ f) x * f' x :=
        (integral_comp_mul_deriv'' (h.cont_f.mono hsub)
          (fun x hx => ((h.deriv_f x (h.mem hp hq hx)).hasDerivAt
            (h.mem_nhds hp hq hx)).hasDerivWithinAt)
          (h.cont_f'.mono hsub) (h.cont_g hp hq)).symm
    _ = ∫ x in p..q, x * f' x :=
        integral_congr fun x hx => by
          simp only [Function.comp_apply, h.inverse x (hsub hx)]
    _ = H f F q - H f F p :=
        integral_eq_sub_of_hasDeriv_right (h.cont_H.mono hsub)
          (fun x hx => (h.hasDerivAt_H (h.mem hp hq hx)
            (h.mem_nhds hp hq hx)).hasDerivWithinAt)
          (continuousOn_id.mul (h.cont_f'.mono hsub)).intervalIntegrable

/--
`H` is strictly increasing. By the mean value theorem `F y - F x = f ξ (y - x)` with `ξ < y`, so
`H y - H x > x (f y - f x) ≥ 0`.
-/
theorem H_strictMonoOn (h : Setup f f' F g D) : StrictMonoOn (H f F) D := by
  intro x hx y hy hxy
  have hsub : Icc x y ⊆ D := h.interval.out hx hy
  obtain ⟨ξ, hξ, hslope⟩ := exists_hasDerivAt_eq_slope F f hxy (h.cont_F.mono hsub)
    fun z hz => (h.deriv_F z (hsub (Ioo_subset_Icc_self hz))).hasDerivAt
      (Filter.mem_of_superset (Ioo_mem_nhds hz.1 hz.2) (Ioo_subset_Icc_self.trans hsub))
  have hpos : 0 < y - x := sub_pos.2 hxy
  rw [eq_div_iff hpos.ne'] at hslope
  have h1 : f ξ < f y := h.strictMono (hsub (Ioo_subset_Icc_self hξ)) hy hξ.2
  have h2 : f x < f y := h.strictMono hx hy hxy
  have h3 : 0 ≤ x * (f y - f x) := mul_nonneg (h.nonneg x hx) (sub_nonneg.2 h2.le)
  have h4 : f ξ * (y - x) < f y * (y - x) := mul_lt_mul_of_pos_right h1 hpos
  unfold H
  nlinarith

/--
With `c = f a` and `d = f q`, the two areas agree exactly when `H q = H a + (F b - F a)`.
-/
theorem area_eq_iff (h : Setup f f' F g D) (ha : a ∈ D) (hb : b ∈ D) (hq : q ∈ D) :
    ∫ y in f a..f q, g y = ∫ x in a..b, f x ↔ H f F q = H f F a + (F b - F a) := by
  rw [h.integral_inverse ha hq, h.integral_f ha hb, sub_eq_iff_eq_add']

/--
If the area is nonnegative and `H` reaches the required value somewhere on `D`, there is exactly
one `d` in the range of `f` that works.
-/
theorem existsUnique_d (h : Setup f f' F g D) (ha : a ∈ D) (hb : b ∈ D)
    (hA : 0 ≤ ∫ x in a..b, f x) (hr : ∃ r ∈ D, H f F a + (F b - F a) ≤ H f F r) :
    ∃! d, d ∈ f '' D ∧ ∫ y in f a..d, g y = ∫ x in a..b, f x := by
  obtain ⟨r, hrD, hr⟩ := hr
  rw [h.integral_f ha hb] at hA
  have hsub := h.uIcc_subset ha hrD
  obtain ⟨q, hq, hqH⟩ : H f F a + (F b - F a) ∈ H f F '' uIcc a r :=
    intermediate_value_uIcc (h.cont_H.mono hsub) (Icc_subset_uIcc ⟨by linarith, hr⟩)
  refine ⟨f q, ⟨mem_image_of_mem f (hsub hq), (h.area_eq_iff ha hb (hsub hq)).2 hqH⟩, ?_⟩
  rintro _ ⟨⟨s, hs, rfl⟩, hsA⟩
  have hsH := (h.area_eq_iff ha hb hs).1 hsA
  rw [h.H_strictMonoOn.injOn hs (hsub hq) (hsH.trans hqH.symm)]

end Setup

end SidewaysIntegral
