```@meta
CurrentModule = SmoreExamples
```

# CM posterior pipeline

`cm_posterior_pipeline.jl` takes data and a grid of complex model (CM) parameter sets, each with a fitted and profiled surrogate model (SM), and finds the CM parameter sets that are consistent with the data.

!!! tierbrief
    This is the SmoreFit.jl notebook: `buildPosterior`, the three bridges, the
    posterior weights, and scores at CM parameter values between the CM
    parameter sets of the grid.

!!! tierfull
    The SM is an exponential decay, ``y(t) = a\,e^{-bt}``, and the CM
    parameters `cm_a` and `cm_b` set ``a`` and ``b`` directly, so the answer
    can be checked by eye. The CM parameter sets form a 6 × 6 grid. The CM
    output at each one is the SM curve at 12 time points with a standard
    deviation of 0.2, and one `fitSurrogate` call and one
    `quantifyUncertainty` call fit and profile the SM at all 36.

    The data are made the same way at a CM parameter set the grid does not
    contain, `(cm_a, cm_b) = (2.7, 0.45)`, and are passed to `buildPosterior`
    as a `CMData` with a single CM parameter set. `buildPosterior` profiles the SM
    against the data and scores each CM parameter set by how well its
    confidence intervals (CIs) for the SM parameters overlap those from the
    data. In the rendered copy 3 of the 36 CM parameter sets are accepted,
    and the one with the highest score is `(2.6, 0.44)`, the CM parameter
    set of the grid nearest the true one.

    The notebook then compares the three bridges on the same input, turns the
    scores into weights with `posteriorWeights`, and uses `posteriorScore` and
    `inPosterior` to score CM parameter values between those of the grid, on a
    40 × 40 grid and at single points. It uses neither the identifiability
    gate nor the elbow threshold; for those see the
    [gate page of SmoreFit.jl](https://drbergman-lab.github.io/SmoreFit.jl/stable/man/gate/).

## Open it

```julia
using SmoreExamples
run_example("cm_posterior_pipeline.jl")
```

## Rendered copy

[Open the rendered notebook](../rendered/cm_posterior_pipeline.html)

```@eval
Main.rendered_notebook_note("cm_posterior_pipeline.jl")
```

## What it does

| Section of the notebook | What happens | Smore names used |
|---|---|---|
| 1 CM Parameter Set UQ | Builds the 6 × 6 grid, puts the CM output at all 36 CM parameter sets into one `CMData`, fits and profiles the SM at each | `CustomSurrogateModel`, `GridCMSample`, `ParameterPrior`, `ProfileLikelihood`, `CMData`, `SMFitProblem`, `fitSurrogate`, `quantifyUncertainty` |
| 2 The Surrogate Model | States the SM | |
| 3 Real Observational Data | Builds the data as a `CMData` with one CM parameter set | `CMData` |
| 4 Build the Posterior | Calls `buildPosterior` with the SM and the data, then with an `SMFitProblem`, and checks that the scores agree | `buildPosterior`, `SMFitProblem` |
| 5 Visualize the Posterior on the CM Grid | Heat map of the scores on the grid, with the accepted CM parameter sets marked | `scoreGrid` |
| 6 Bridge-Method Comparison | Repeats `buildPosterior` with `bridge = :box_overlap`, `:data_trace_in_box` and `:symmetric_trace` | `buildPosterior`, `scoreGrid` |
| 7 Graded Posterior | Normalises the scores to weights and maps them onto the grid | `posteriorWeights`, `reshapeToGrid` |
| 8 Interior Queries | Scores a 40 × 40 grid of CM parameter values and single points; applies the default and other thresholds | `posteriorScore`, `inPosterior` |
| 9 Wrap-Up | Table of the whole pipeline and things to try | |

## Packages and where to read more

| Package | What the notebook uses from it | Read more |
|---|---|---|
| Smore.jl | `using Smore` | [Pipeline](https://drbergman-lab.github.io/Smore.jl/stable/man/pipeline/) |
| SmoreBase.jl | `CustomSurrogateModel`, `GridCMSample`, `ParameterPrior`, `ProfileLikelihood`, `CMData`, `SMFitProblem`, `fitSurrogate`, `quantifyUncertainty`, `reshapeToGrid` | [Fitting](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/fitting/), [Uncertainty](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/uncertainty/), [CI interpolation](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/ci_interpolation/) |
| SmoreFit.jl | `buildPosterior` and its `bridge` keyword, `scoreGrid`, `posteriorWeights`, `posteriorScore`, `inPosterior` and its `min_score` keyword; the fields `scores`, `accepted` and `cm_sample` of the result | [Posterior](https://drbergman-lab.github.io/SmoreFit.jl/stable/man/posterior/), [Bridges](https://drbergman-lab.github.io/SmoreFit.jl/stable/man/bridges/), [Results](https://drbergman-lab.github.io/SmoreFit.jl/stable/man/results/), [Interior queries](https://drbergman-lab.github.io/SmoreFit.jl/stable/man/interior/) |
| Plots.jl | `heatmap`, `scatter!`, `plot` | |

!!! tierdev
    The notebook calls one internal function,
    `SmoreBase._evaluate(sm, t, p, "default")`, to generate the CM output and
    the data from the SM. It is not part of SmoreBase.jl's public interface,
    so a SmoreBase.jl release can break those cells.

    Some of the notebook's own text is out of step with its code. Section 1
    says "With 25 points" where the grid has 36, and refers to "synthetic
    flat profiles used in Step 7", which `logistic_growth_pipeline.jl` does
    not use. The numbers on this page come from the code and the rendered
    copy.

!!! tierjournal "2026-05-24 — The SmoreFit.jl notebook"
    `cm_posterior_pipeline.jl` was added as the notebook for SmoreFit.jl.
    (Commit `43b06ae`.)

!!! tierjournal "2026-11-12 — Jaccard score with SmoreFit.jl 0.6"
    Smore.jl 0.7 brought SmoreFit.jl 0.6, where the `:box_overlap` bridge
    scores overlap as the Jaccard index by default. The notebook's bridge
    table and list of defaults were updated, with a pointer to
    `box_score = :data_normalized` for the earlier score. The results barely
    moved: the same 3 of 36 CM parameter sets are accepted, the top one is
    unchanged, and the threshold examples give the same answers. (Pull
    request #19.)

!!! tierjournal "2026-11-19 — A paragraph on what the result records"
    With Smore.jl 0.8, the notebook gained a paragraph on the fields of the
    posterior that record how it was built: `data_problem`, `interp`, and the
    profile settings in `data_profiles.method` and `uq_results[i].method`.
    (Pull request #20.)
