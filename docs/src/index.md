```@meta
CurrentModule = SmoreExamples
```

# SmoreExamples

Documentation for [SmoreExamples](https://github.com/drbergman-lab/SmoreExamples.jl).

A bundle of runnable [Pluto](https://plutojl.org) notebooks demonstrating the
SmoreVerse modeling pipeline.

## Installation

SmoreExamples requires Julia 1.10.10 or later. It is registered in the [BergmanLabRegistry](https://github.com/drbergman-lab/BergmanLabRegistry), which you add once per Julia installation together with Julia's General registry (Julia adds General by itself only when no other registry is installed). In the Julia REPL, press `]` to enter the package manager, then run:

```
pkg> registry add General
pkg> registry add https://github.com/drbergman-lab/BergmanLabRegistry
pkg> add SmoreExamples
```

`add SmoreExamples` installs [Smore.jl](https://github.com/drbergman-lab/Smore.jl) and [Pluto.jl](https://plutojl.org) with it.

## Available examples

Call [`list_examples`](@ref) to see every bundled notebook and its title:

```@example
using SmoreExamples # hide
list_examples()
```

Open any of them in Pluto with [`run_example`](@ref):

```julia
using SmoreExamples
run_example("cm_posterior_pipeline.jl")
```

The notebooks are copied to a temporary directory (pass `dir = "/your/path"` to
keep edits) and opened with the `SmoreExamples` project activated. Omit the name
to open `logistic_growth_pipeline.jl`.

## API

```@index
```

```@autodocs
Modules = [SmoreExamples]
```
