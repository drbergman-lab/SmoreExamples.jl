# SmoreExamples.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://drbergman-lab.github.io/SmoreExamples.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://drbergman-lab.github.io/SmoreExamples.jl/dev/)
[![Build Status](https://github.com/drbergman-lab/SmoreExamples.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/drbergman-lab/SmoreExamples.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/drbergman-lab/SmoreExamples.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/drbergman-lab/SmoreExamples.jl)

SmoreExamples.jl bundles five [Pluto](https://plutojl.org) notebooks that run the Smore pipeline on small synthetic problems: fitting a surrogate model (SM) to the output of a complex model (CM), profiling the SM parameters, building a posterior on CM parameters from data, and a global sensitivity analysis. The package holds the notebooks and two functions, `list_examples` and `run_example`, that list and open them; the modeling code the notebooks call is in the Smore packages.

The [documentation](https://drbergman-lab.github.io/SmoreExamples.jl/stable/) has a page for each notebook, with a rendered copy that can be read without installing anything. Each [release](https://github.com/drbergman-lab/SmoreExamples.jl/releases) also carries the rendered copies of that version as HTML files.

## Installation

SmoreExamples.jl requires Julia 1.10.10 or later. It is registered in the [BergmanLabRegistry](https://github.com/drbergman-lab/BergmanLabRegistry), which you add once per Julia installation. In the Julia REPL, press `]` to reach the `pkg>` prompt, then run the lines below. The first line is needed only on a new Julia installation, which does not yet have Julia's General registry.

```
pkg> registry add General
pkg> registry add https://github.com/drbergman-lab/BergmanLabRegistry
pkg> add SmoreExamples
```

`add SmoreExamples` installs [Smore.jl](https://github.com/drbergman-lab/Smore.jl) and Pluto.jl with it.

## Quick start

```julia
using SmoreExamples
list_examples()
```

```
5 example notebooks (run with `run_example("<file>")`):
  cm_posterior_pipeline.jl       CM Posterior from Real Data (SmoreFit)
  logistic_growth_pipeline.jl    The SmoreVerse Pipeline: Logistic Growth Tutorial
  nonidentifiability.jl          Non-Identifiability: Logistic Growth in the Exponential Phase
  replicate_runs_custom_loss.jl  Custom Loss Function: Fitting to Raw Replicate Runs
  single_obs_custom_data.jl      Custom CM Data: Single Observation Per Parameter Set

Launch one with, e.g., `run_example("cm_posterior_pipeline.jl")`.
```

Open a notebook in your web browser:

```julia
run_example("logistic_growth_pipeline.jl")
```

`run_example` copies the bundled notebooks to a temporary folder, starts a Pluto server, and opens the notebook you name; with no name it opens `logistic_growth_pipeline.jl`. The call does not return while the server runs: stop it with `Ctrl+C`. The first time a notebook runs, Pluto installs the packages the notebook loads (Smore.jl, Plots.jl and, in most notebooks, Distributions.jl) into an environment of the notebook's own, which can take several minutes.

To keep your edits, give a folder. A notebook that is already in the folder is not overwritten:

```julia
run_example("logistic_growth_pipeline.jl"; dir = "smore_notebooks")
```

In an interactive session, `using SmoreExamples` prints the list of notebooks. To stop that, set `ENV["SMOREEXAMPLES_QUIET"] = "true"` before loading the package.

[Running the notebooks](https://drbergman-lab.github.io/SmoreExamples.jl/stable/man/running/) in the documentation covers the rest, including how to start Pluto yourself.

## Bundled notebooks

| Notebook | What it shows |
|---|---|
| [`logistic_growth_pipeline.jl`](https://drbergman-lab.github.io/SmoreExamples.jl/stable/examples/logistic_growth_pipeline/) | The pipeline from start to end on a logistic-growth SM: fit, profile-likelihood confidence intervals (CIs) and prediction sampling with SmoreBase.jl, then EFAST and Morris global sensitivity with SmoreGSA.jl. Start here. |
| [`nonidentifiability.jl`](https://drbergman-lab.github.io/SmoreExamples.jl/stable/examples/nonidentifiability/) | The same SM on a short window in the exponential phase, where the carrying capacity is not identifiable: a flat profile, a CI with both sides open, and sampled predictions that spread apart. |
| [`cm_posterior_pipeline.jl`](https://drbergman-lab.github.io/SmoreExamples.jl/stable/examples/cm_posterior_pipeline/) | SmoreFit.jl: build a posterior on CM parameters from data with `buildPosterior`, compare the three bridges, and score CM parameter values between the grid points. |
| [`single_obs_custom_data.jl`](https://drbergman-lab.github.io/SmoreExamples.jl/stable/examples/single_obs_custom_data/) | A user-defined `AbstractCMData` subtype for one CM run per CM parameter set, with the standard deviation from a constant coefficient of variation. |
| [`replicate_runs_custom_loss.jl`](https://drbergman-lab.github.io/SmoreExamples.jl/stable/examples/replicate_runs_custom_loss/) | A user-defined loss, wrapped in `CustomLoss`: a mean absolute error over raw replicate runs kept in a user-defined `AbstractCMData` subtype. |

## Related packages

| Package | What it does |
|---|---|
| [Smore.jl](https://github.com/drbergman-lab/Smore.jl) | Loads the three packages below with one `using Smore` |
| [SmoreBase.jl](https://github.com/drbergman-lab/SmoreBase.jl) | CM data, SMs, fitting the SM, profiling the SM parameters |
| [SmoreFit.jl](https://github.com/drbergman-lab/SmoreFit.jl) | Posterior on CM parameters from data |
| [SmoreGSA.jl](https://github.com/drbergman-lab/SmoreGSA.jl) | Global sensitivity of SM outputs to CM parameters |
