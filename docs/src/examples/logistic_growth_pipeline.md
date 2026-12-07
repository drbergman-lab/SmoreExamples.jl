```@meta
CurrentModule = SmoreExamples
```

# Logistic growth pipeline

`logistic_growth_pipeline.jl` fits a logistic-growth surrogate model (SM) to synthetic complex model (CM) output, profiles its two parameters, samples predictions, and runs a global sensitivity analysis over a grid of CM parameter sets.

!!! tierbrief
    Read this notebook first. It uses SmoreBase.jl for the fit, the profile
    and the sampling, and SmoreGSA.jl for the sensitivity analysis.

!!! tierfull
    The CM output is synthetic, so that every result can be checked against a
    known answer. Its mean is the logistic curve
    ``y(t) = K / (1 + (K/y_0 - 1)\,e^{-rt})`` with ``y_0 = 0.01``, ``r = 0.6``
    and ``K = 4``, at 21 time points from 0 to 20, with a standard deviation
    of 0.05 at every time point. The SM is the same curve with ``r`` and ``K``
    free, so the fit should return 0.6 and 4, and it does. The time window
    runs past the inflection point and into saturation, so the data constrain
    both parameters: both sides of both confidence intervals (CIs) are
    bounded. [Non-identifiability](nonidentifiability.md) repeats the fit on a
    shorter window, where they are not.

    For the sensitivity analysis the notebook builds a 3 × 5 grid of CM
    parameter sets, `cm_r` and `cm_K`, which set the SM's ``r`` and ``K``
    directly. The answer is therefore known in advance: the value at the last
    time point, where ``y \approx K``, should depend almost only on `cm_K`,
    and a value early in the exponential phase almost only on `cm_r`. In the
    rendered copy the first-order indices are about 0.98 in both cases. The
    sensitivity numbers change from one run to the next, the EFAST indices in
    the third decimal place and the Morris values by more. The
    notebook seeds the `rng` it passes to `runSensitivity`, and that generator
    makes the SM parameter draws; the CM parameter points that EFAST and
    Morris choose come from Julia's default generator, which the notebook
    does not seed.

## Open it

```julia
using SmoreExamples
run_example("logistic_growth_pipeline.jl")
```

!!! tierdev
    This is the notebook `run_example()` opens when no name is given; the
    default is the `name` argument in `src/SmoreExamples.jl`.

## Rendered copy

[Open the rendered notebook](../rendered/logistic_growth_pipeline.html)

```@eval
Main.rendered_notebook_note("logistic_growth_pipeline.jl")
```

## What it does

| Section of the notebook | What happens | Smore names used |
|---|---|---|
| 1 CM Data | Puts the mean and standard deviation at 21 time points into a `CMData` | `CMData`, `n_times`, `n_variables`, `n_conditions`, `n_cm_param_sets` |
| 2 The Surrogate Model | Wraps the closed-form logistic function as the SM | `CustomSurrogateModel` |
| 3 Parameter Prior | Sets the prior range, ``r \in [0.01, 2]`` and ``K \in [0.5, 10]``, and bundles SM, data and prior | `ParameterPrior`, `SMFitProblem` |
| 4 Fitting the SM | Fits from the starting values `[0.5 5.0]` and plots the fit | `fitSurrogate`, `SMFitPlot` |
| 5 Profile Likelihood UQ | Profiles each SM parameter on 25 points and reads off the 95% CI | `quantifyUncertainty`, `ProfileLikelihood` |
| 6 Sampling SM Predictions | Makes 200 draws of the SM parameters from the profiles and evaluates the SM at each | `sampleSMPredictions` |
| 7 Global Sensitivity Analysis | Fits and profiles the SM at 15 CM parameter sets held in one `CMData`, sets the prior range of the CM parameters, then runs EFAST, Morris, and EFAST again with a two-output `outputFn` | `GridCMSample`, `fitSurrogate`, `quantifyUncertainty`, `ParameterPrior`, `runSensitivity`, `EFAST`, `Morris`, `sensitivity_S1`, `sensitivity_ST` |
| 8 Next | Points to the [CM posterior pipeline](cm_posterior_pipeline.md) | |

## Packages and where to read more

| Package | What the notebook uses from it | Read more |
|---|---|---|
| Smore.jl | `using Smore`, which loads the three packages below | [Smore.jl documentation](https://drbergman-lab.github.io/Smore.jl/stable/) |
| SmoreBase.jl | `CMData` and its size accessors, `CustomSurrogateModel`, `ParameterPrior`, `SMFitProblem`, `fitSurrogate`, `SMFitPlot`, `ProfileLikelihood`, `quantifyUncertainty`, `sampleSMPredictions`, `GridCMSample` | [Data](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/data/), [Models](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/models/), [Fitting](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/fitting/), [Uncertainty](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/uncertainty/), [Sampling](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/sampling/) |
| SmoreGSA.jl | `runSensitivity`, `EFAST`, `Morris`, `sensitivity_S1`, `sensitivity_ST` | [Sensitivity](https://drbergman-lab.github.io/SmoreGSA.jl/stable/man/sensitivity/) |
| Plots.jl | `plot` on the fit, the profiles, the sampled predictions and the sensitivity results, through the plot recipes of SmoreBase.jl and SmoreGSA.jl | [SmoreBase.jl plotting](https://drbergman-lab.github.io/SmoreBase.jl/stable/ext/plotting/), [SmoreGSA.jl plotting](https://drbergman-lab.github.io/SmoreGSA.jl/stable/ext/plotting/) |
| Random, Statistics | `Random.MersenneTwister` to seed the sampling and the sensitivity runs, `mean` | |

!!! tierdev
    The notebook also loads Distributions.jl without calling it, and calls one
    internal function, `SmoreBase._evaluate(sm, t, p, "default")`, to show the
    matrix an SM returns. That function is not part of SmoreBase.jl's public
    interface, so a SmoreBase.jl release can break the cell.

    The line under the fit summary prints `-result.errors[1]` with the label
    "NLL at fit". `errors` holds the loss at the fitted parameters, which for
    `GaussianNLL` is the negative log-likelihood, so the number printed is the
    log-likelihood.

!!! tierjournal "2026-05-20 — The first notebook"
    `logistic_growth_pipeline.jl` was added as the package's first notebook.
    (Commit `5c3d591`.)

!!! tierjournal "2026-06-23 — The window runs to saturation"
    Decided: the time grid is `0:1:20` (21 points), past the inflection point
    and into saturation, so that both SM parameters are identifiable, and the
    sensitivity analysis uses the same logistic SM with CM parameters `cm_r`
    and `cm_K`.
    Replaced: a grid of `0:0.5:5`, on which `K` had no upper CI bound, and a
    separate exponential-decay SM for the sensitivity analysis. The
    short-window case moved to `nonidentifiability.jl`. (Pull request #10.)
