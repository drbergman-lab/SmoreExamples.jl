```@meta
CurrentModule = SmoreExamples
```

# Custom CM data

`single_obs_custom_data.jl` defines a data container of its own for complex model (CM) output that has one run per CM parameter set and no measured standard deviation, and fits a surrogate model (SM) to it.

!!! tierbrief
    This is the worked example of the first extension point of SmoreBase.jl:
    a subtype of `AbstractCMData`. The rest of the pipeline runs on it
    unchanged.

!!! tierfull
    `CMData` holds a mean and a standard deviation at every time point. With a
    single run there is no standard deviation to compute, so the notebook
    takes the noise from a model instead: a constant coefficient of variation,
    ``\sigma(t) = \mathrm{cv} \cdot |y(t)|`` with ``\mathrm{cv} = 0.1``. Its
    container, `SingleObsCMData`, stores the observations and the one number
    `cv`, and returns the standard deviation whenever the loss asks for it.

    Two types and a few methods are enough. The container is a subtype of
    `AbstractCMData`. A second type, a subtype of `AbstractCMDataSlice`, is
    the view of one CM parameter set that the fit works on. The methods tell
    SmoreBase.jl how to cut the container down to one CM parameter set, how
    many CM parameter sets there are, what the times are, and where the
    default loss, `GaussianNLL`, finds the mean, the standard deviation and
    the covariance. With those in place `SMFitProblem`, `fitSurrogate`,
    `quantifyUncertainty` and `sampleSMPredictions` are called exactly as
    they are with a `CMData`.

    The SM and the true values are those of the
    [Logistic growth pipeline](logistic_growth_pipeline.md), on 11 time points
    from 0 to 5. As in [Non-identifiability](nonidentifiability.md), that
    window does not constrain ``K``: in the rendered copy the confidence
    interval (CI) of ``r`` has two bounded sides and both sides of the CI of
    ``K`` are open.

## Open it

```julia
using SmoreExamples
run_example("single_obs_custom_data.jl")
```

## Rendered copy

[Open the rendered notebook](../rendered/single_obs_custom_data.html)

```@eval
Main.rendered_notebook_note("single_obs_custom_data.jl")
```

## What it does

| Section of the notebook | What happens | Smore names used |
|---|---|---|
| 1 The Custom Data Type | Defines `SingleObsCMData`, `SingleObsCMDataSlice` and their methods | `AbstractCMData`, `AbstractCMDataSlice`, `n_cm_param_sets`, and the SmoreBase.jl functions in the next table |
| 2 CM Data | Evaluates the logistic curve once and stores it with `cv = 0.10` | |
| 3 The Surrogate Model | Wraps the logistic function as the SM | `CustomSurrogateModel` |
| 4 Parameter Prior | Sets the prior range and bundles the problem | `ParameterPrior`, `SMFitProblem` |
| 5 Fitting the SM | Fits with the default loss | `fitSurrogate` |
| 6 Profile Likelihood UQ | Profiles each SM parameter on 25 points | `quantifyUncertainty`, `ProfileLikelihood` |
| 7 Sampling SM Predictions | Makes 200 draws of the SM parameters from the profiles and plots the trajectories | `sampleSMPredictions` |
| 8 Summary | Lists the steps for a data type of your own | |

## The methods the notebook defines

| Method | Defined on | What it returns |
|---|---|---|
| `SmoreBase._sliceCmParamSet(data, i)` | `SingleObsCMData` | A `SingleObsCMDataSlice` that views CM parameter set `i` |
| `SmoreBase.n_cm_param_sets(data)` | `SingleObsCMData` | The number of CM parameter sets |
| `SmoreBase._times(data)` | both types | The time points |
| `SmoreBase._mean(slice)` | `SingleObsCMDataSlice` | The observations |
| `SmoreBase._sd(slice)` | `SingleObsCMDataSlice` | `cv .* abs.(obs)`, computed at each call |
| `SmoreBase._cov(slice)` | `SingleObsCMDataSlice` | `nothing`: no full covariance |

!!! tierdev
    Apart from `n_cm_param_sets`, these functions are not exported, hence the
    `SmoreBase.` prefix. They are the interface SmoreBase.jl documents for
    this extension point; its
    [custom data page](https://drbergman-lab.github.io/SmoreBase.jl/stable/extend/custom_data/)
    is the reference for which methods are required and which have defaults.

## Packages and where to read more

| Package | What the notebook uses from it | Read more |
|---|---|---|
| Smore.jl | `using Smore` | [Smore.jl documentation](https://drbergman-lab.github.io/Smore.jl/stable/) |
| SmoreBase.jl | The names in the two tables above | [Custom data](https://drbergman-lab.github.io/SmoreBase.jl/stable/extend/custom_data/), [Data](https://drbergman-lab.github.io/SmoreBase.jl/stable/man/data/) |
| Plots.jl | `plot`, `scatter!`, and `plot` on the profiles and the sampled predictions | [SmoreBase.jl plotting](https://drbergman-lab.github.io/SmoreBase.jl/stable/ext/plotting/) |
| Random | `Random.MersenneTwister` to seed the sampling | |

!!! tierdev
    The notebook loads Distributions.jl and Statistics without calling them.
    Its fit summary prints `-result.errors[1]` under the label "NLL at fit";
    that number is the log-likelihood (see the note on the
    [Logistic growth pipeline](logistic_growth_pipeline.md) page). The last
    cell ends with a code line,
    `SmoreBase._sd(d::SingleObsCMDataSlice) = fill(d.cv, size(d.obs))`, that
    no text introduces and no cell runs: it is the method for a constant
    standard deviation, not the one the notebook uses.

!!! tierjournal "2026-05-22 — The two custom-data notebooks"
    `single_obs_custom_data.jl` and `replicate_runs_custom_loss.jl` were
    added. The data types in them define `n_cm_param_sets` (then named
    `n_param_sets`) but not `n_times`, `n_variables` or `n_conditions`:
    `fitSurrogate` needs the first to check the starting values, and does not
    need the others. (Commit `82b6a83`.)
