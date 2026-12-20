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

    Pluto writes a `# ╔═╡ <cell id>` line before every cell, and it starts
    with `# ` too. `_example_title` treats a `md"""` block as closed only at
    a line holding nothing but `"""`, so a marker after such a block is not
    read as a title (the `_example_title` test set in `test/runtests.jl`
    checks this). A block that closes on a line with other text, such as
    `md"""Some text"""` on one line, stays open, and the next marker becomes
    the title.

## Open a notebook

!!! tierbrief
    [`run_example`](@ref) copies the notebooks to a folder, starts a Pluto
    server, and opens the notebook you name in your web browser.

!!! tierfull
    Give the full file name, with `.jl`. With no name, `run_example()` opens
    `logistic_growth_pipeline.jl`. The call does not return while the Pluto
    server runs: the notebook is used in the browser, and `Ctrl+C` in the REPL
    stops the server.

    Pluto's package manager gives each notebook an environment of its own,
    set out in the notebook file, which holds Smore.jl to the version the
    notebook was written for. The first time a notebook runs, Pluto installs
    the packages that the notebook loads into that environment: Smore.jl,
    Plots.jl and, in four of the five notebooks, Distributions.jl. That can
    take several minutes.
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
    versions a notebook runs with are the newest that the `[compat]` section
    of the notebook's own project cell (`PLUTO_PROJECT_TOML_CONTENTS`)
    allows, which matches SmoreExamples.jl's `Project.toml`. And the
    `Pkg.instantiate()` call writes a `Manifest.toml` into the
    SmoreExamples.jl package folder. Every later notebook process reads it and
    instantiates from it again when the startup expression runs, although no
    notebook cell runs in that environment.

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
    On a remote computer `run_example` works as it is: when no browser
    opens, Pluto prints the address, which you can reach through SSH port
    forwarding. `run_example` serves on Pluto's default host and port and
    tries to open a browser; to pick the port or host, or to stop the browser
    attempt, start Pluto yourself. Copy the notebook first: the files of an
    installed package are read-only, and Pluto saves into the notebook file
    while it runs. Pluto.jl is installed together with SmoreExamples.jl, but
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
    The rendered copies are made by running each notebook every time this
    site is built, and each page states the package versions that ran it. Opening one needs an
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
    the versions in `docs/src/rendered/versions.toml`. CI runs it before
    `docs/make.jl`; to build the site locally, run it first:
    `julia --project=. docs/render_notebooks.jl`. The `notebook-assets` job in
    `.github/workflows/TagBot.yml` runs it again at the release's tag after TagBot makes a
    release, and attaches the HTML files to that release.
