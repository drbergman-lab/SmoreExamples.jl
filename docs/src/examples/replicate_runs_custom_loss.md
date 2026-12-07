```@meta
CurrentModule = SmoreExamples
```

# Custom loss

`replicate_runs_custom_loss.jl` fits a surrogate model (SM) with a loss function of its own, a mean absolute error over the raw replicate runs of the complex model (CM).

!!! tierbrief
    This is the worked example of the second extension point of SmoreBase.jl:
    a function wrapped in `CustomLoss` and passed to `SMFitProblem` with the
    `loss` keyword.

!!! tierfull
    The default loss, `GaussianNLL`, sees only a mean and a standard deviation
    at each time point. The notebook keeps all ten replicate runs instead, in
    a data container of its own, `ReplicateCMData`, built the same way as the
    one in [Custom CM data](single_obs_custom_data.md). Nine runs are the
    logistic curve with noise; the tenth drifts upward away from it.

    The loss is an ordinary Julia function,
    `replicate_mae(A_pred, slice, condition_index)`. `A_pred` is the SM's
    prediction for one condition, with times in rows and variables in
    columns. `slice` is the data for one CM parameter set. The function
    returns one number: the absolute difference between the prediction and
    each replicate, summed over time and averaged over the replicates.
    `SMFitProblem(sm, data, prior; loss = CustomLoss(replicate_mae))` puts it
    in the place of `GaussianNLL`, and `fitSurrogate`, `quantifyUncertainty`
    and `sampleSMPredictions` then use it.

    `quantifyUncertainty` treats the loss as a negative log-likelihood. A
    mean absolute error is not one, so the interval ends in this notebook
    show where the loss rises by a fixed amount above its minimum; they are
    not confidence intervals (CIs) at the stated level. The time window, 0 to
    5, is the short one of [Non-identifiability](nonidentifiability.md), so
    ``K`` is not constrained here either: in the rendered copy both sides of
    its interval are open, and the fitted ``K`` is far from the true value
    of 4.

## Open it

```julia
using SmoreExamples
run_example("replicate_runs_custom_loss.jl")
```

## Rendered copy

[Open the rendered notebook](../rendered/replicate_runs_custom_loss.html)

```@eval
Main.rendered_notebook_note("replicate_runs_custom_loss.jl")
```

## What it does

| Section of the notebook | What happens | Smore names used |
|---|---|---|
| 1 The Custom Data Type | Defines `ReplicateCMData`, which holds the runs in a five-dimensional array, and `ReplicateCMDataSlice` | `AbstractCMData`, `AbstractCMDataSlice`, `n_cm_param_sets`, `SmoreBase._sliceCmParamSet`, `SmoreBase._times` |
| 2 CM Data | Generates ten replicate runs at 11 time points, one of them an outlier | |
| 3 The Surrogate Model | Wraps the logistic function as the SM | `CustomSurrogateModel` |
| 4 Custom Loss Function | Defines `replicate_mae` | |
| 5 Parameter Prior | Sets the prior range | `ParameterPrior` |
| 6 Fitting | Bundles the problem with the custom loss and fits | `SMFitProblem`, `CustomLoss`, `fitSurrogate` |
| 7 Profile Likelihood UQ | Profiles each SM parameter on 25 points with the same loss | `quantifyUncertainty`, `ProfileLikelihood` |
| 8 Sampling SM Predictions | Makes 200 draws of the SM parameters from the profiles and plots the trajectories | `sampleSMPredictions` |
| 9 Summary | Lists the steps for a loss of your own | |

## Packages and where to read more

| Package | What the notebook uses from it | Read more |
|---|---|---|
| Smore.jl | `using Smore` | [Smore.jl documentation](https://drbergman-lab.github.io/Smore.jl/stable/) |
| SmoreBase.jl | The names in the table above | [Custom loss](https://drbergman-lab.github.io/SmoreBase.jl/stable/extend/custom_loss/), [Custom data](https://drbergman-lab.github.io/SmoreBase.jl/stable/extend/custom_data/), [Models](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/models/) |
| Plots.jl | `plot`, `plot!`, and `plot` on the profiles and the sampled predictions | [SmoreBase.jl plotting](https://drbergman-lab.github.io/SmoreBase.jl/stable/ext/plotting/) |
| Random | `Random.MersenneTwister` to seed the replicate noise and the sampling | |

!!! tierdev
    The third argument of a custom loss is the index of the condition, as
    the `CustomLoss` docstring in SmoreBase.jl says and as `replicate_mae`
    uses it (`slice.runs[:, :, r, ki]`, where the fourth axis of the slice is
    the condition). The notebook's text calls that argument
    `cm_param_set_index` in two places; the CM parameter set has already been
    selected by the time the loss is called.

    Because the loss is custom, the data types define no `_mean`, `_sd` or
    `_cov`: only `GaussianNLL` calls those. The notebook loads
    Distributions.jl and Statistics without calling them.

!!! tierjournal "2026-05-22 — The loss is given to SMFitProblem"
    `replicate_runs_custom_loss.jl` was added, with the loss specified in
    `SMFitProblem`. It defined two losses, a mean absolute error and a mean
    squared error, and compared the two fits. (Commit `82b6a83`, which also
    added `single_obs_custom_data.jl`.)

!!! tierjournal "2026-07-02 — One loss, no comparison"
    The notebook was cut down to the mean absolute error loss; the mean
    squared error loss and the comparison of the two fits were removed.
    (Pull request #14.)
