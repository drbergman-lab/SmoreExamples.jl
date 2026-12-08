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
| `docs/make.jl` | Builds this site. Defines `rendered_notebook_note`, which the notebook pages call |
| `docs/journal.jl` | Collects the `!!! tierjournal` blocks into `docs/src/dev/journal.md` and checks the order of tier blocks |
| `docs/render_notebooks.jl` | Runs the notebooks and writes their rendered copies. Run by hand, not by `make.jl` |
| `docs/src/rendered/` | The rendered copies (`<name>.html`) and `versions.toml`. Generated, and committed |
| `docs/src/assets/tiers.css`, `docs/src/assets/tiers.js` | The depth selector of this site, shared with the other Smore packages |
| `docs/src/examples/<name>.md` | One page per notebook |
| `.github/workflows/CI.yml` | Tests on Julia `lts`, `1` and `pre`; the `docs` job builds and deploys this site and runs the doctests |

## What happens in `run_example`

!!! tierbrief
    The steps of `run_example("nonidentifiability.jl"; dir = "smore_notebooks")`,
    in `src/SmoreExamples.jl`.

1. The destination is `dir`, created with `mkpath`, or a new `mktempdir(; prefix = "SmoreExamples_")` when `dir` is `nothing`.
2. Every `.jl` file in `examplesdir()` that is not already in the destination is copied there and made writable (`chmod` to `0o644`).
3. With a temporary destination, a warning says that edits will be lost.
4. The path of the requested notebook is printed, and `Pluto.run(notebook = path, workspace_custom_startup_expr = startup)` starts the server. `startup` is `import Pkg; Pkg.activate(<package folder>); Pkg.instantiate()`.
5. Pluto opens the notebook and starts a process for it, which runs `startup`.
6. Pluto's package manager reads the notebook's `using` lines, builds an environment for the notebook with Smore.jl, Plots.jl and, in four of the five notebooks, Distributions.jl, installs what is missing, and makes that environment the active one in the notebook process.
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
    `Project.toml` does not decide which Smore.jl a notebook runs with. The
    notebooks in `examples/` carry no environment of their own, so each new
    copy gets the newest versions the registries allow. `versions.toml` in
    `docs/src/rendered/` records the versions the rendered copies ran with.

!!! tierjournal "2026-05-21 — One dependency on Smore.jl"
    The package was renamed from SMoReExamples to SmoreExamples, and its three
    dependencies on SMoReBase, SMoReGloS and SMoReParS were replaced by one on
    Smore.jl. (Commit `42e49de`.)

!!! tierjournal "2026-07-01 — Plots.jl in place of CairoMakie"
    The notebooks' figures moved from CairoMakie to Plots.jl. CairoMakie left
    `[deps]`; Plots.jl was added under `[extras]` and `[compat]`, not under
    `[deps]`. (Commit `3843398`.)

## Invariants

- **Only notebooks in `examples/`.** Every `.jl` file there is listed by `list_examples` and copied by `run_example`. A helper script in that folder would show up as a notebook.
- **A notebook's first `md"""` cell starts with a `# ` heading.** That heading is its title in the list. Without one the title falls back to the file name.
- **No cell calls `Pkg.activate`, `Pkg.add` or `Pkg.develop`.** Any of these turns Pluto's package manager off for the notebook. The notebook then runs in the SmoreExamples.jl project, activated by the startup expression, which has no Plots.jl: `using Plots` works only where Plots.jl happens to be in the user's default environment.
- **Notebooks are committed without an environment.** Pluto adds two cells holding a `Project.toml` and a `Manifest.toml` when it saves a notebook it has run. The files in `examples/` do not have them. Opening a file of the repository in Pluto adds them, so open a copy.
- **`__init__` is silent outside interactive sessions and never throws.** Tests, docs builds and scripts load the package without output.
- **The exports are `run_example` and `list_examples`.**
- **The doctests pin the list.** The docstrings of `list_examples` and `ExampleList` show the five notebooks, and the one of `ExampleInfo` shows the first, so the docs job fails when a notebook is added, removed or retitled until they are updated.
- **A rendered copy matches its notebook.** `docs/make.jl` compares a hash of each notebook with the one in `docs/src/rendered/versions.toml` and stops the build when they differ.
- **`docs/src/dev/` holds only `architecture.md` and `journal.md`.** The depth selector hides exactly these two sidebar entries below the Dev and Journal depths.

!!! tierjournal "2026-07-02 — The notebooks say \"CM parameter set\""
    The notebooks moved from "cohort" and `n_param_sets` to "CM param_set" and
    `n_cm_param_sets`, with Smore.jl 0.4 (pull request #13). Later the same
    day the prose changed from "CM param_set" to "CM parameter set" (pull
    request #14).

!!! tierjournal "2026-07-07 — CustomSurrogateModel in every notebook"
    The notebooks use `CustomSurrogateModel` where they used
    `AnalyticalSurrogateModel`. (Pull request #15; the release that requires
    the Smore.jl version with `CustomSurrogateModel` followed on 2026-10-30,
    pull request #17.)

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
| Build the docs and run the doctests | `julia --project=docs docs/make.jl` |

## Adding a notebook

!!! tierbrief
    `nonidentifiability.jl` is the model to follow: it was added as one file
    in `examples/`, with a row in the README table and links to it from the
    notebooks it complements.

1. Write the notebook in Pluto, outside the repository. Start it with a `md"""` cell whose first line is the `# ` title, and load packages with plain `using` lines.
2. Copy it to `examples/<name>.jl` without the two environment cells Pluto appended (the ones that define `PLUTO_PROJECT_TOML_CONTENTS` and `PLUTO_MANIFEST_TOML_CONTENTS`), and remove their two lines from the cell order at the end of the file.
3. Update the doctests in the docstrings of `ExampleInfo`, `ExampleList` and `list_examples` in `src/SmoreExamples.jl`.
4. Add the notebook to the table in `README.md`.
5. Write `docs/src/examples/<name>.md` after one of the existing pages, add it to `pages` in `docs/make.jl`, and add it to the tables in `docs/src/index.md` and `docs/src/man/running.md`.
6. Render it: `julia --project=. docs/render_notebooks.jl <name>.jl`.
7. Run the tests and build the docs.

!!! tierdev
    After editing an existing notebook, only step 6 is needed, plus the page
    if what the notebook does has changed.
