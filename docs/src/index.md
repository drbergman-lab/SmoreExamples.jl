```@meta
CurrentModule = SmoreExamples
```

# SmoreExamples.jl

SmoreExamples.jl bundles five [Pluto](https://plutojl.org) notebooks that run the Smore pipeline on small synthetic problems.

!!! tierbrief
    Install the package, call [`list_examples`](@ref) to see the notebooks, and
    open one with [`run_example`](@ref). Each notebook also has a page on this
    site with a rendered copy, so you can read it without installing anything.

!!! tierfull
    The Smore packages put a fast surrogate model (SM) in the place of a slow
    complex model (CM). The SM is fitted to CM output at each CM parameter set,
    and the fitted SM parameters, with their confidence intervals (CIs), are
    then compared with data or analysed for sensitivity. SmoreExamples.jl has
    no modelling code of its own. It holds the notebooks, each a complete
    worked example that runs in about half a minute on a laptop once its
    packages are installed, and two functions that list and open them.

## Where the notebooks sit in the pipeline

!!! tierbrief
    The pipeline is: CM output and data → fit the SM (SmoreBase.jl) → profile
    the SM parameters (SmoreBase.jl) → posterior on CM parameters (SmoreFit.jl)
    or sensitivity (SmoreGSA.jl). Smore.jl loads the three packages, and every
    notebook starts with `using Smore`.

| Pipeline step | Package | Notebook |
|---|---|---|
| CM output and data → fit the SM | SmoreBase.jl | [Logistic growth pipeline](examples/logistic_growth_pipeline.md); with a user-defined data container, [Custom CM data](examples/single_obs_custom_data.md); with a user-defined loss, [Custom loss](examples/replicate_runs_custom_loss.md) |
| Profile the SM parameters | SmoreBase.jl | [Logistic growth pipeline](examples/logistic_growth_pipeline.md); when a CI side is open, [Non-identifiability](examples/nonidentifiability.md) |
| Posterior on CM parameters | SmoreFit.jl | [CM posterior pipeline](examples/cm_posterior_pipeline.md) |
| Sensitivity | SmoreGSA.jl | [Logistic growth pipeline](examples/logistic_growth_pipeline.md) |

## Installation

SmoreExamples.jl requires Julia 1.10.10 or later. It is registered in the [BergmanLabRegistry](https://github.com/drbergman-lab/BergmanLabRegistry), which you add once per Julia installation. In the Julia REPL, press `]` to reach the `pkg>` prompt, then run the lines below. The first line is needed only on a new Julia installation, which does not yet have Julia's General registry.

```
pkg> registry add General
pkg> registry add https://github.com/drbergman-lab/BergmanLabRegistry
pkg> add SmoreExamples
```

`add SmoreExamples` installs [Smore.jl](https://github.com/drbergman-lab/Smore.jl) and [Pluto.jl](https://plutojl.org) with it.

!!! tierjournal "2026-12-07 — The install block lists the General registry"
    Decided: `pkg> registry add General` is the first line of the install
    block. In an empty Julia depot, adding the BergmanLabRegistry first means
    Julia never installs General on its own, and `add SmoreExamples` then
    fails to resolve the dependencies that live in General. (Pull request #21.)

## First steps

!!! tierbrief
    `list_examples` shows the bundled notebooks. `run_example` opens one in
    your web browser.

!!! tierfull
    Start with `logistic_growth_pipeline.jl`, which goes through the fit, the
    profile, the sampling and the sensitivity analysis in order. The first
    time a notebook opens, Pluto installs the packages the notebook loads,
    which takes several minutes; after that a notebook runs in about half
    a minute.
    [Running the notebooks](man/running.md) has the details.

```@example
using SmoreExamples
list_examples()
```

```julia
run_example("logistic_growth_pipeline.jl")
```

## Where next

- [Running the notebooks](man/running.md): list them, open one, keep your edits.
- The notebooks, in reading order:
  [Logistic growth pipeline](examples/logistic_growth_pipeline.md),
  [Non-identifiability](examples/nonidentifiability.md),
  [CM posterior pipeline](examples/cm_posterior_pipeline.md),
  [Custom CM data](examples/single_obs_custom_data.md),
  [Custom loss](examples/replicate_runs_custom_loss.md).
- [API reference](api.md): `list_examples` and `run_example`.

## Related packages

| Package | What it does | Documentation |
|---|---|---|
| Smore.jl | Loads SmoreBase.jl, SmoreFit.jl and SmoreGSA.jl with one `using Smore` | <https://drbergman-lab.github.io/Smore.jl/stable/> |
| SmoreBase.jl | CM data, SMs, fitting the SM, profiling the SM parameters | <https://drbergman-lab.github.io/SmoreBase.jl/stable/> |
| SmoreFit.jl | Posterior on CM parameters from data | <https://drbergman-lab.github.io/SmoreFit.jl/stable/> |
| SmoreGSA.jl | Global sensitivity of SM outputs to CM parameters | <https://drbergman-lab.github.io/SmoreGSA.jl/stable/> |
