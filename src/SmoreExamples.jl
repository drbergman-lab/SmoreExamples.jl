"""
    SmoreExamples

Runnable Pluto notebooks for the Smore packages (Smore.jl, which loads
SmoreBase.jl, SmoreFit.jl and SmoreGSA.jl). The package exports two functions:
[`list_examples`](@ref) lists the bundled notebooks, and
[`run_example`](@ref) copies them to a folder and opens one in Pluto.
"""
module SmoreExamples

import Pluto

export run_example, list_examples

examplesdir() = joinpath(pkgdir(SmoreExamples), "examples")

"""
    ExampleInfo

One bundled example notebook, as listed by [`list_examples`](@ref).

# Fields

- `file::String`: the notebook's file name, for example
  `"nonidentifiability.jl"`. Pass it to [`run_example`](@ref).
- `title::String`: the first level-1 heading (a line starting with `# `)
  inside a `md\"\"\"` block of the notebook, or the file name without `.jl`
  when there is none. A `## ` heading, or a heading in a one-line `md"..."`
  cell, does not count.

# Examples

```jldoctest
julia> example = list_examples()[1];

julia> example.file
"cm_posterior_pipeline.jl"

julia> example.title
"CM Posterior from Real Data (SmoreFit)"
```
"""
struct ExampleInfo
    file::String
    title::String
end

"""
    ExampleList <: AbstractVector{ExampleInfo}

The value [`list_examples`](@ref) returns: the bundled notebooks as a vector of
[`ExampleInfo`](@ref), sorted by file name. It indexes and iterates like any
vector, and prints as a table of file names and titles.

# Examples

```jldoctest
julia> examples = list_examples();

julia> length(examples)
5

julia> [e.file for e in examples]
5-element Vector{String}:
 "cm_posterior_pipeline.jl"
 "logistic_growth_pipeline.jl"
 "nonidentifiability.jl"
 "replicate_runs_custom_loss.jl"
 "single_obs_custom_data.jl"
```
"""
struct ExampleList <: AbstractVector{ExampleInfo}
    examples::Vector{ExampleInfo}
end

Base.size(l::ExampleList) = size(l.examples)
Base.getindex(l::ExampleList, i::Int) = l.examples[i]

function Base.show(io::IO, ::MIME"text/plain", l::ExampleList)
    if isempty(l)
        print(io, "No example notebooks found in $(examplesdir())")
        return
    end
    width = maximum(length(e.file) for e in l)
    println(io, "$(length(l)) example notebook$(length(l) == 1 ? "" : "s") "
                * "(run with `run_example(\"<file>\")`):")
    for e in l
        println(io, "  ", rpad(e.file, width), "  ", e.title)
    end
    print(io, "\nLaunch one with, e.g., `run_example(\"$(first(l).file)\")`.")
end

# Pull the first Markdown H1 (`# ...`) out of a Pluto notebook's `md\"\"\"` block.
# Only `# ` lines *inside* an md block count, so Pluto cell markers (`# ╔═╡ …`),
# which sit between blocks, are never mistaken for a heading. Falls back to the
# file name (sans extension) if no heading is found.
function _example_title(path::AbstractString)
    in_md = false
    for line in eachline(path)
        s = strip(line)
        if !in_md
            occursin("md\"\"\"", s) && (in_md = true)
        elseif startswith(s, "# ")
            return strip(s[3:end])
        elseif s == "\"\"\""
            in_md = false   # standalone closing delimiter — md block ended without an H1
        end
    end
    return replace(basename(path), r"\.jl$" => "")
end

"""
    list_examples() -> ExampleList

List the example notebooks bundled with SmoreExamples.jl.

Returns an [`ExampleList`](@ref) with one [`ExampleInfo`](@ref) per `.jl` file
in the package's `examples/` directory, sorted by file name. Each entry has the
notebook's `file` name and its `title`. Pass a `file` to [`run_example`](@ref)
to open that notebook in Pluto.

# Examples

```jldoctest
julia> list_examples()
5 example notebooks (run with `run_example("<file>")`):
  cm_posterior_pipeline.jl       CM Posterior from Real Data (SmoreFit)
  logistic_growth_pipeline.jl    The SmoreVerse Pipeline: Logistic Growth Tutorial
  nonidentifiability.jl          Non-Identifiability: Logistic Growth in the Exponential Phase
  replicate_runs_custom_loss.jl  Custom Loss Function: Fitting to Raw Replicate Runs
  single_obs_custom_data.jl      Custom CM Data: Single Observation Per Parameter Set

Launch one with, e.g., `run_example("cm_posterior_pipeline.jl")`.
```

# Extended help

## Developer notes

For anyone adding, removing or retitling a notebook: the title is the first
`# ` heading inside a `md\"\"\"` block of the notebook file, read as text by
`_example_title`; the notebook is not run. This doctest pins the list, so it
fails when a notebook is added, removed or retitled: update it together with
the notebook's page under `docs/src/examples/` and the table in `README.md`.
"""
function list_examples()
    files = sort!(filter(f -> endswith(f, ".jl"), readdir(examplesdir())))
    return ExampleList([ExampleInfo(f, _example_title(joinpath(examplesdir(), f)))
                        for f in files])
end

"""
    run_example(name = "logistic_growth_pipeline.jl"; dir = nothing) -> Nothing

Open the bundled example notebook `name` in Pluto.

Copies every bundled notebook to `dir`, starts a Pluto server, and opens the
copy of `name` in the default web browser. The call does not return while the
server runs; stop the server with `Ctrl+C`, after which it returns `nothing`.

Pluto's package manager gives each notebook an environment of its own, set out
in the notebook file, which holds Smore.jl to the version the notebook was
written for. The first time a notebook runs, Pluto installs the packages the
notebook loads (Smore.jl, Plots.jl and, in most notebooks, Distributions.jl) into
that environment, which can take several minutes. Smore.jl comes from the BergmanLabRegistry, so that
registry must be installed, as it is after installing SmoreExamples.jl.

# Arguments

- `name::AbstractString = "logistic_growth_pipeline.jl"`: file name of a bundled
  notebook, including `.jl`, as listed by [`list_examples`](@ref).

# Keyword arguments

- `dir::Union{AbstractString, Nothing} = nothing`: where the notebooks are
  copied. `nothing` copies them to a new temporary directory, which Julia
  deletes when it exits, and prints a warning saying so. A path copies them to
  that directory, creating it if needed; a notebook file already there is left
  as it is, so edits from an earlier session are kept.

# Examples

```julia
using SmoreExamples
run_example("nonidentifiability.jl"; dir = "smore_notebooks")
```

# Extended help

## Developer notes

For anyone changing `run_example` or the notebooks: `name` is joined to `dir`
and handed to `Pluto.run(notebook = ...)` without a check against
[`list_examples`](@ref), so a name that is not a bundled file fails inside
Pluto with a `SystemError`. `run_example` also passes a
`workspace_custom_startup_expr` that activates and instantiates the
SmoreExamples.jl project in the notebook process. With Pluto's package
manager on, which it is for the bundled notebooks because none of them
calls `Pkg.activate`, Pluto then switches the process to the notebook's own
environment, and that is the environment the cells run in.
"""
function run_example(name::AbstractString = "logistic_growth_pipeline.jl";
                     dir::Union{AbstractString, Nothing} = nothing)
    dest_dir = dir === nothing ? mktempdir(; prefix = "SmoreExamples_") : (mkpath(dir); dir)

    for fname in readdir(examplesdir())
        endswith(fname, ".jl") || continue
        dest_file = joinpath(dest_dir, fname)
        isfile(dest_file) && continue
        cp(joinpath(examplesdir(), fname), dest_file)
        chmod(dest_file, 0o644)
    end

    if dir === nothing
        @warn "Examples copied to a temporary directory — any edits will be lost when Julia exits.\n" *
              "Pass `dir = \"/your/path\"` to save to a persistent location." _file=nothing
    end
    dest = joinpath(dest_dir, name)
    println("Opening: $dest")
    startup = "import Pkg; Pkg.activate($(repr(pkgdir(SmoreExamples)))); Pkg.instantiate()"
    Pluto.run(notebook = dest, workspace_custom_startup_expr = startup)
end

function __init__()
    # Greet the user with the available examples when the package loads.
    # Stay quiet during tests, docs builds, and other non-interactive sessions.
    (isinteractive() && get(ENV, "SMOREEXAMPLES_QUIET", "") != "true") || return
    try
        io = stderr
        printstyled(io, "SmoreExamples\n"; bold = true)
        show(io, MIME"text/plain"(), list_examples())
        printstyled(io, "\n\nSet ENV[\"SMOREEXAMPLES_QUIET\"] = \"true\" before "
                      * "`using SmoreExamples` to hide this message.\n"; color = :light_black)
    catch err
        @debug "SmoreExamples.__init__ could not list examples" exception = err
    end
    return
end

end
