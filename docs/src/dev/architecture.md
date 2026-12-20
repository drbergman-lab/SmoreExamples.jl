```@meta
CurrentModule = SmoreExamples
```

# Architecture

Where each part of SmoreExamples.jl lives, what happens when a notebook is opened, and how to add a notebook.

## Module map

| Path | What lives there |
|---|---|
| `src/SmoreExamples.jl` | The whole package, in one file: `examplesdir`, the types `ExampleInfo` and `ExampleList` (with the `show` method that prints the table), `_example_title`, `list_examples`, `run_example`, and `__init__`, which prints the list in an interactive session |
| `examples/*.jl` | The five Pluto notebooks. They ship with the package, and `list_examples` reads this folder at run time |
| `test/runtests.jl` | The test suite |
| `Project.toml` | Dependencies of the package: Pluto.jl, Smore.jl, Distributions.jl. Plots.jl is under `[extras]` and `[compat]` only |
| `docs/make.jl` | Builds this site. Defines `rendered_notebook_note`, which the notebook pages call, and passes `tierAssets(@__DIR__)` as the site's assets. `tierAssets` writes `docs/src/assets/tiers.css` and `docs/src/assets/tiers.js` (both git-ignored), returns them as the assets, and warns when tier blocks on a page are out of order (brief, full, dev) or use an unknown tier name |
| `docs/Project.toml` | Dependencies of the docs environment: Documenter.jl, SmoreExamples.jl, and [DocumenterTiers.jl](https://github.com/drbergman-lab/DocumenterTiers.jl), which provides the depth selector |
| `docs/render_notebooks.jl` | Runs the notebooks and writes their rendered copies. The `docs` CI job runs it before `make.jl` |
| `docs/src/rendered/` | The rendered copies (`<name>.html`) and `versions.toml`. Generated and git-ignored |
| `docs/src/examples/<name>.md` | One page per notebook |
| `.github/workflows/CI.yml` | Tests on Julia `lts`, `1` and `pre`; the `docs` job renders the notebooks, builds and deploys this site, and runs the doctests |

## What happens in `run_example`

!!! tierbrief
    The steps of `run_example("nonidentifiability.jl"; dir = "smore_notebooks")`,
    in `src/SmoreExamples.jl`.

1. The destination is `dir`, created with `mkpath`, or a new `mktempdir(; prefix = "SmoreExamples_")` when `dir` is `nothing`.
2. Every `.jl` file in `examplesdir()` that is not already in the destination is copied there and made writable (`chmod` to `0o644`).
3. With a temporary destination, a warning says that edits will be lost.
4. The path of the requested notebook is printed, and `Pluto.run(notebook = path, workspace_custom_startup_expr = startup)` starts the server. `startup` is `import Pkg; Pkg.activate(<package folder>); Pkg.instantiate()`.
5. Pluto opens the notebook and starts a process for it, which runs `startup`.
6. Pluto's package manager reads the notebook's project cell (`PLUTO_PROJECT_TOML_CONTENTS`), which lists Smore.jl, Plots.jl and, in four of the five notebooks, Distributions.jl, Random and Statistics, with `[compat]` bounds that hold Smore.jl to the version this release was written for. It resolves that environment, installs what is missing, and makes it the active one in the notebook process.
7. The cells run. Pluto writes the environment into the notebook copy.

!!! tierdev
    `list_examples` is simpler: it lists the `.jl` files in `examplesdir()`,
    sorts them, and reads each file's title with `_example_title`.

## Three environments

| Environment | Defined by | Used for |
|---|---|---|
| The package | `Project.toml` | Loading SmoreExamples.jl, the tests, `docs/render_notebooks.jl` |
| The docs | `docs/Project.toml` | `docs/make.jl` and the doctests |
| One per notebook | The `using` lines of the notebook, resolved by Pluto against the installed registries | Running the notebook's cells |

!!! tierdev
    The third row is why the notebooks can load Plots.jl although it is not a
    dependency of the package, and why the `[compat]` bound on Smore.jl in
    `Project.toml` does not decide which Smore.jl a notebook runs with: the
    `[compat]` in each notebook's project cell does. With no manifest cell,
    each new copy gets the newest versions those bounds allow. `versions.toml`
    in `docs/src/rendered/` records the versions the rendered copies ran with.

## Invariants

- **Only notebooks in `examples/`.** Every `.jl` file there is listed by `list_examples` and copied by `run_example`. A helper script in that folder would show up as a notebook.
- **A notebook's first `md"""` cell starts with a `# ` heading.** That heading is its title in the list. Without one the title falls back to the file name.
- **No cell calls `Pkg.activate`, `Pkg.add` or `Pkg.develop`.** Any of these turns Pluto's package manager off for the notebook. The notebook then runs in the SmoreExamples.jl project, activated by the startup expression, which has no Plots.jl: `using Plots` works only where Plots.jl happens to be in the user's default environment.
- **Notebooks are committed with a project cell and no manifest cell.** Pluto adds a cell holding a `Manifest.toml` when it saves a notebook it has run. The files in `examples/` do not have it. Opening a file of the repository in Pluto adds it, so open a copy.
- **`__init__` is silent outside interactive sessions and never throws.** Tests, docs builds and scripts load the package without output.
- **The exports are `run_example` and `list_examples`.**
- **The doctests pin the list.** The docstrings of `list_examples` and `ExampleList` show the five notebooks, and the one of `ExampleInfo` shows the first, so the docs job fails when a notebook is added, removed or retitled until they are updated.
- **A rendered copy matches its notebook.** CI renders every notebook before each docs build. Locally, `docs/make.jl` compares a hash of each notebook with the one in `docs/src/rendered/versions.toml` and stops the build when they differ.
- **Only the architecture page is hidden from the sidebar by depth.** The default `gates` keyword of `tierAssets`, `["dev/architecture" => :dev]`, hides every sidebar link whose URL contains `/dev/architecture` below the Dev depth, except the link to the page being read. A further Dev-only page needs its own entry in `gates` in `docs/make.jl`; without one it shows at every depth.
- **The selector's files are not copied into this repository.** A change to the selector is made in DocumenterTiers.jl.

## Tests

!!! tierbrief
    The suite is one file, `test/runtests.jl`, and runs in a few seconds. It
    checks that `list_examples` returns existing `.jl` files with non-empty
    titles, and that `_example_title` finds a heading and falls back to the
    file name. It does not run the notebooks and does not call `run_example`;
    `docs/render_notebooks.jl` runs them, and stops at the first cell that
    errors.

| Task | Command |
|---|---|
| Set up the package environment, once per clone (`Manifest.toml` is git-ignored) | `julia --project=. -e 'using Pkg; Pkg.instantiate()'` |
| Run the tests | `julia --project=. -e 'using Pkg; Pkg.test()'` |
| Run the test file without `Pkg.test` (needs the set-up line) | `julia --project=. test/runtests.jl` |
| Run one test | No command: the suite is one file with one nested `@testset` (`"_example_title"`), and the line above is the smallest unit |
| Run one notebook and render it (needs the set-up line) | `julia --project=. docs/render_notebooks.jl nonidentifiability.jl` |
| Set up the docs environment | `julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()'` |
| Build the docs and run the doctests (render the notebooks first) | `julia --project=docs docs/make.jl` |

## Adding a notebook

!!! tierbrief
    `nonidentifiability.jl` is the model to follow: it was added as one file
    in `examples/`, with a row in the README table and links to it from the
    notebooks it complements.

1. Write the notebook in Pluto, outside the repository. Start it with a `md"""` cell whose first line is the `# ` title, and load packages with plain `using` lines.
2. Copy it to `examples/<name>.jl`. Keep the project cell Pluto appended (it defines `PLUTO_PROJECT_TOML_CONTENTS`) and set its `[compat]` to the bounds in `Project.toml` (`Smore = "0.9"`, `Plots = "1"`, `Distributions = "0.25"`). Remove the manifest cell (it defines `PLUTO_MANIFEST_TOML_CONTENTS`) and its line in the cell order at the end of the file.
3. Update the doctests in the docstrings of `ExampleInfo`, `ExampleList` and `list_examples` in `src/SmoreExamples.jl`.
4. Add the notebook to the table in `README.md`.
5. Write `docs/src/examples/<name>.md` after one of the existing pages, add it to `pages` in `docs/make.jl`, and add it to the tables in `docs/src/index.md` and `docs/src/man/running.md`.
6. Render it to check that every cell runs: `julia --project=. docs/render_notebooks.jl <name>.jl`. CI renders it again for the site.
7. Run the tests and build the docs.

!!! tierdev
    After editing an existing notebook, nothing else is needed, apart from the
    page if what the notebook does has changed.
