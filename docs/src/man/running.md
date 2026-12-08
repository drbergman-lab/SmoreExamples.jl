```@meta
CurrentModule = SmoreExamples
```

# Running the notebooks

List the bundled notebooks and open one in [Pluto](https://plutojl.org).

## List the notebooks

!!! tierbrief
    [`list_examples`](@ref) returns the bundled notebooks, and prints them as a
    table of file names and titles.

!!! tierfull
    The value is an [`ExampleList`](@ref), a vector with one
    [`ExampleInfo`](@ref) per notebook, sorted by file name. Each entry has a
    `file`, which is the name [`run_example`](@ref) takes, and a `title`. Each
    notebook has a page on this site that says what it shows:
    [Logistic growth pipeline](../examples/logistic_growth_pipeline.md),
    [Non-identifiability](../examples/nonidentifiability.md),
    [CM posterior pipeline](../examples/cm_posterior_pipeline.md),
    [Custom CM data](../examples/single_obs_custom_data.md) and
    [Custom loss](../examples/replicate_runs_custom_loss.md).

```@example running
using SmoreExamples
examples = list_examples()
```

```@example running
examples[3].file, examples[3].title
```

!!! tierdev
    `list_examples` reads `examples/*.jl` in the installed package
    (`SmoreExamples.examplesdir()`) each time it is called. The title is the
    first `# ` heading inside a `md"""` block, found by reading the file as
    text in `_example_title` (`src/SmoreExamples.jl`); the notebook is not run.
    A notebook with no such heading gets its file name without `.jl`.

!!! tierjournal "2026-06-22 — list_examples and the list printed on load"
    Added `list_examples`, the `ExampleInfo` and `ExampleList` types, and the
    list printed when the package is loaded in an interactive session, with
    `SMOREEXAMPLES_QUIET` to turn it off. (Pull request #9.)

!!! tierjournal "2026-06-23 — Titles come only from headings inside md blocks"
    Decided: `_example_title` leaves a `md"""` block at its closing `"""`,
    so a `# ` line counts as the title only inside such a block. Until then
    the block was never left, and in a notebook whose first block has no
    heading the next `# ╔═╡ <cell id>` marker, which Pluto writes before every
    cell, was read as the title. The test suite has a case for it. (Pull
    request #10.)

## Open a notebook

!!! tierbrief
    [`run_example`](@ref) copies the notebooks to a folder, starts a Pluto
    server, and opens the notebook you name in your web browser.

!!! tierfull
    Give the full file name, with `.jl`. With no name, `run_example()` opens
    `logistic_growth_pipeline.jl`. The call does not return while the Pluto
    server runs: the notebook is used in the browser, and `Ctrl+C` in the REPL
    stops the server.

    Pluto's package manager gives each notebook an environment of its own.
    The first time a notebook runs, Pluto installs the packages that the
    notebook loads into that environment: Smore.jl, Plots.jl and, in four of
    the five notebooks, Distributions.jl. That can take several minutes.
    Smore.jl comes from the BergmanLabRegistry, so the registry must be
    installed, which it is after the
    [installation steps](../index.md#Installation). After that first run, a
    notebook runs from start to end in about half a minute.

```julia
using SmoreExamples
run_example("cm_posterior_pipeline.jl")
```

!!! tierdev
    `run_example` joins `name` to the folder and passes the path to
    `Pluto.run(notebook = ...)` without checking it against `list_examples`.
    A name that is not a bundled file, for example one without `.jl`, fails
    inside Pluto with a `SystemError` that says the file does not exist.

    `run_example` also passes Pluto a `workspace_custom_startup_expr` that
    runs `Pkg.activate(pkgdir(SmoreExamples)); Pkg.instantiate()` in the
    notebook process. For the bundled notebooks that activation does not
    last: none of them calls `Pkg.activate`, so Pluto's package manager is on,
    and it switches the process to the notebook's own environment before any
    cell runs (checked with Pluto 1.1.0: `Base.active_project()` in the
    notebook process is a `pkg_envs` folder in Pluto's scratch space, and
    `LOAD_PATH` is `["@", "@stdlib"]`). Two things follow. The package
    versions a notebook runs with are the newest the installed registries
    allow, not those the `[compat]` section of SmoreExamples.jl's
    `Project.toml` allows. And the `Pkg.instantiate()` call writes a
    `Manifest.toml` into the SmoreExamples.jl package folder. Every later
    notebook process reads it and instantiates from it again when the startup
    expression runs, although no notebook cell runs in that environment.

!!! tierjournal "2026-05-21 — run_example opens a copy, not the bundled file"
    Decided: `run_example` copies every bundled notebook to a writable folder
    and opens the copy, with a temporary folder and a warning as the default,
    and passes a `workspace_custom_startup_expr` that activates the
    SmoreExamples.jl project. (Commit `f9a1420`.)

!!! tierjournal "2026-12-07 — The notebooks run in Pluto's environment, not the package's"
    Found while writing these pages, with Pluto 1.1.0: the startup expression
    activates the SmoreExamples.jl project, and Pluto's package manager then
    replaces it with the notebook's own environment before any cell runs. The
    project is the active one only for a notebook with a cell that calls
    `Pkg.activate`, `Pkg.add` or `Pkg.develop`, which no bundled notebook
    has. The docs said the notebook opens "with the SmoreExamples project
    activated"; they now describe what runs.
    Open: whether to drop the startup expression, whose only lasting effect
    is a `Manifest.toml` in the package folder, and whether to fix the
    notebooks' package versions by committing them with their environments.

## Keep your edits

!!! tierbrief
    By default the copies go to a temporary folder, which Julia deletes when
    it exits. Pass `dir` to put them in a folder of your own.

!!! tierfull
    `run_example` creates the folder if it does not exist and copies all five
    notebooks into it. A notebook file that is already in the folder is left
    as it is, so calling `run_example` again with the same `dir` opens your
    edited copy. To get the bundled version of a notebook back, delete or
    rename your copy and call `run_example` again. A relative path is taken
    from Julia's current working directory.

    Pluto records the notebook's environment, with the exact package versions,
    inside the notebook file. A kept copy therefore opens with the same
    package versions next time.

```julia
run_example("cm_posterior_pipeline.jl"; dir = "smore_notebooks")
```

## Hide the list printed on load

!!! tierbrief
    In an interactive session, `using SmoreExamples` prints the list of
    notebooks. Set `SMOREEXAMPLES_QUIET` to `"true"` before loading the
    package to stop that.

!!! tierfull
    Scripts and other non-interactive sessions never print the list. The
    variable can also be set outside Julia, for example in the shell that
    starts it.

```julia
ENV["SMOREEXAMPLES_QUIET"] = "true"
using SmoreExamples
```

!!! tierdev
    The list is printed to `stderr` by `__init__` in `src/SmoreExamples.jl`,
    when `isinteractive()` is true and the variable is not exactly `"true"`.
    An error while listing is caught and logged at debug level, so a problem
    with the `examples/` folder cannot stop the package from loading.

## Start Pluto yourself

!!! tierbrief
    To choose Pluto's own options, such as the port or whether a browser
    opens, copy a notebook out of the package and pass the copy to
    `Pluto.run`.

!!! tierfull
    `run_example` always tries to open a browser and always serves on
    Pluto's default host and port. On a remote computer it still works: when
    no browser opens, Pluto prints the address, which you can reach through
    SSH port forwarding. To pick the port or host, or to stop the browser
    attempt, start Pluto yourself. Copy the notebook first: the files of an installed
    package are read-only, and Pluto saves into the notebook file while it
    runs. Pluto.jl is installed together with SmoreExamples.jl, but
    `import Pluto` needs it in your active environment, so add it there
    (`pkg> add Pluto`). Pluto's package manager installs the notebook's
    packages exactly as it does under `run_example`.

```@example running
source = joinpath(pkgdir(SmoreExamples), "examples", "nonidentifiability.jl")
notebook = cp(source, joinpath(mktempdir(), "nonidentifiability.jl"))
chmod(notebook, 0o644)
basename(notebook)
```

```julia
import Pluto
Pluto.run(notebook = notebook, launch_browser = false, port = 1235)
```

## Read a notebook without running it

!!! tierbrief
    Each notebook's page on this site links a rendered copy: a static HTML
    page with every cell and its output.

!!! tierfull
    The rendered copies are made ahead of time by running each notebook, and
    each page states the package versions that ran it. Opening one needs an
    internet connection, because the page loads Pluto's display code from the
    jsDelivr content delivery network.

| Notebook | Page |
|---|---|
| `logistic_growth_pipeline.jl` | [Logistic growth pipeline](../examples/logistic_growth_pipeline.md) |
| `nonidentifiability.jl` | [Non-identifiability](../examples/nonidentifiability.md) |
| `cm_posterior_pipeline.jl` | [CM posterior pipeline](../examples/cm_posterior_pipeline.md) |
| `single_obs_custom_data.jl` | [Custom CM data](../examples/single_obs_custom_data.md) |
| `replicate_runs_custom_loss.jl` | [Custom loss](../examples/replicate_runs_custom_loss.md) |

!!! tierdev
    `docs/render_notebooks.jl` makes the copies. It runs each notebook in a
    `Pluto.ServerSession` with no browser, stops if a cell errors, writes
    `docs/src/rendered/<name>.html` with `Pluto.generate_html`, and records
    the versions in `docs/src/rendered/versions.toml`. `docs/make.jl` does not
    run it; the output is committed. Run it again after changing a notebook:
    `julia --project=. docs/render_notebooks.jl`.

!!! tierjournal "2026-12-07 — Rendered notebooks are committed, not built with the site"
    Decided: the static HTML copies are made by hand with
    `docs/render_notebooks.jl` and committed under `docs/src/rendered/`, with
    the versions that made them in `versions.toml`.
    Rejected: running the notebooks in `docs/make.jl`. On a computer with
    every package already installed the five notebooks take about two minutes;
    on the CI runner Pluto's package manager would first install and
    precompile Smore.jl and Plots.jl on every build, and a new release of any
    of those packages could fail the site build of a repository that had not
    changed.
    Cost: the five files are 4.1 MB, about 1 MB compressed, added to the
    repository each time they are made again.
