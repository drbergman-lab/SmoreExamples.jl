```@meta
CurrentModule = SmoreExamples
```

# Non-identifiability

`nonidentifiability.jl` fits the logistic-growth surrogate model (SM) to complex model (CM) output from the exponential phase only, and shows how the profile and the sampled predictions reveal that the carrying capacity is not identifiable.

!!! tierbrief
    The fit returns a value for both SM parameters. The profile shows that
    the data constrain only one of them: both sides of the confidence interval
    (CI) of ``K`` are open.

!!! tierfull
    The model, the true values (``r = 0.6``, ``K = 4``), the prior range and
    the number of time points are those of the
    [Logistic growth pipeline](logistic_growth_pipeline.md). The only change
    is the time window: 21 points from 0 to 5, where the curve reaches about
    0.19 and the carrying capacity of 4 has no visible effect.

    `fitSurrogate` still returns a point estimate of ``K``. The profile of
    ``r`` crosses the 95% threshold on both sides, which gives a CI with two
    bounded sides. The profile of ``K`` stays above the threshold over the
    whole prior range, so neither side has a crossing: `ci_lower` and
    `ci_upper` of that profile are both `nothing`, which is what an open side
    looks like in the result. The sampled predictions agree with the data
    inside the window and spread apart toward its end, where curves with
    different ``K`` begin to separate.

## Open it

```julia
using SmoreExamples
run_example("nonidentifiability.jl")
```

## Rendered copy

[Open the rendered notebook](../rendered/nonidentifiability.html)

```@eval
Main.rendered_notebook_note("nonidentifiability.jl")
```

## What it does

| Section of the notebook | What happens | Smore names used |
|---|---|---|
| 1 CM Data | Puts the logistic curve at 21 time points from 0 to 5, with standard deviation 0.05, into a `CMData` | `CMData` |
| 2 The Surrogate Model | Wraps the logistic function as the SM, sets the prior range and bundles the problem | `CustomSurrogateModel`, `ParameterPrior`, `SMFitProblem` |
| 3 Fit | Fits from `[0.5 5.0]` and plots the fit | `fitSurrogate`, `SMFitPlot` |
| 4 Profile likelihood reveals the non-identifiability | Profiles each SM parameter on 25 points; tabulates the CI ends, with a dash for an open side | `quantifyUncertainty`, `ProfileLikelihood` |
| 5 Prediction envelope fans out | Makes 200 draws of the SM parameters from the profiles and plots the trajectories | `sampleSMPredictions` |

## Packages and where to read more

| Package | What the notebook uses from it | Read more |
|---|---|---|
| Smore.jl | `using Smore` | [Smore.jl documentation](https://drbergman-lab.github.io/Smore.jl/stable/) |
| SmoreBase.jl | `CMData`, `CustomSurrogateModel`, `ParameterPrior`, `SMFitProblem`, `fitSurrogate`, `SMFitPlot`, `ProfileLikelihood`, `quantifyUncertainty`, `sampleSMPredictions` | [Uncertainty](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/uncertainty/) for open and bounded CI sides, [Sampling](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/sampling/) |
| Plots.jl | `plot` on the fit, the profiles and the sampled predictions | [SmoreBase.jl plotting](https://drbergman-lab.github.io/SmoreBase.jl/stable/ext/plotting/) |
| Random | `Random.MersenneTwister` to seed the sampling | |

!!! tierdev
    The notebook loads Distributions.jl and Statistics without calling them.
    Its fit summary prints `-result.errors[1]` under the label "NLL at fit";
    that number is the log-likelihood (see the note on the
    [Logistic growth pipeline](logistic_growth_pipeline.md) page). The CM
    output has no noise added to its mean, so the fit lands on the true ``K``
    even though the data do not constrain it.

!!! tierjournal "2026-06-23 — The short window gets its own notebook"
    Decided: the exponential-phase window, on which ``K`` is not identifiable,
    is shown in a notebook of its own, and `logistic_growth_pipeline.jl` uses
    a window that runs to saturation.
    Until then the main notebook used the short window, so its first profile
    had an open CI side. (Pull request #10.)
