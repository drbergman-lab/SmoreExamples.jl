# AGENTS.md — SmoreExamples.jl

SmoreExamples.jl ships five Pluto notebooks that demonstrate the Smore packages (Smore.jl, which loads SmoreBase.jl, SmoreFit.jl and SmoreGSA.jl), and two exported functions to list and open them. It has no modeling code. The whole package is `src/SmoreExamples.jl`; the notebooks are `examples/*.jl`.

Entry points:

- `list_examples()` in `src/SmoreExamples.jl`: returns an `ExampleList` (a vector of `ExampleInfo(file, title)`) read from `examples/`.
- `run_example(name = "logistic_growth_pipeline.jl"; dir = nothing)` in `src/SmoreExamples.jl`: copies the notebooks to `dir` (a temporary folder by default) and calls `Pluto.run`. It starts a server, opens a browser and blocks.

## Commands

Run every command from the repository root and pass `--project` explicitly.

| Task | Command |
|---|---|
| Set up the package environment, once per clone (`Manifest.toml` is git-ignored; the test-file and render commands need it) | `julia --project=. -e 'using Pkg; Pkg.instantiate()'` |
| Run the tests | `julia --project=. -e 'using Pkg; Pkg.test()'` |
| Run the test file directly | `julia --project=. test/runtests.jl` |
| Run one test | No command: the suite is one file with one nested `@testset` (`"_example_title"`); the line above is the smallest unit |
| Set up the docs environment | `julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path=pwd())); Pkg.instantiate()'` |
| Build the docs (runs the doctests) | `julia --project=docs docs/make.jl` |
| Run only the doctests | `julia --project=docs -e 'using Documenter, SmoreExamples; DocMeta.setdocmeta!(SmoreExamples, :DocTestSetup, :(using SmoreExamples); recursive=true); doctest(SmoreExamples)'` |
| Run one notebook without a browser and render it | `julia --project=. docs/render_notebooks.jl nonidentifiability.jl` |
| Render all notebooks (about two minutes) | `julia --project=. docs/render_notebooks.jl` |

The BergmanLabRegistry must be installed for any of these: `pkg> registry add https://github.com/drbergman-lab/BergmanLabRegistry`.

## Layout

| Path | Contents |
|---|---|
| `src/SmoreExamples.jl` | The module: `examplesdir`, `ExampleInfo`, `ExampleList`, `_example_title`, `list_examples`, `run_example`, `__init__` |
| `examples/*.jl` | The notebooks. Every `.jl` file here is treated as a notebook |
| `test/runtests.jl` | Tests of `list_examples` and `_example_title`. They do not run notebooks |
| `docs/make.jl` | Site build; defines `rendered_notebook_note`, called from `@eval` blocks on the notebook pages. Passes `tierAssets(@__DIR__)` from DocumenterTiers.jl as the site's assets: it writes `docs/src/assets/tiers.css` and `docs/src/assets/tiers.js` (both git-ignored), returns them as the assets, and warns when tier blocks on a page are out of order (brief, full, dev) or use an unknown tier name |
| `docs/Project.toml` | The docs environment: Documenter.jl, DocumenterTiers.jl (the depth selector, <https://github.com/drbergman-lab/DocumenterTiers.jl>) and SmoreExamples.jl |
| `docs/render_notebooks.jl` | Writes `docs/src/rendered/<name>.html` and `docs/src/rendered/versions.toml`. CI's docs job runs it before `make.jl`; its output is git-ignored |
| `docs/src/examples/<name>.md` | One page per notebook |

## Invariants

- Do not call `run_example` in a test, a doctest or an `@example` block. It blocks and opens a browser.
- `__init__` prints the notebook list only when `isinteractive()` and `ENV["SMOREEXAMPLES_QUIET"] != "true"`. It must stay silent in tests and docs builds, and must not throw.
- The exports are `run_example` and `list_examples`. `ExampleInfo` and `ExampleList` are documented but not exported.
- Only notebooks go in `examples/`. A notebook's first `md"""` cell starts with a `# ` heading, which is its title in `list_examples`.
- No notebook cell calls `Pkg.activate`, `Pkg.add` or `Pkg.develop`. That would turn off Pluto's package manager, which is what installs Plots.jl for the notebooks.
- Each notebook is committed with Pluto's project cell (`PLUTO_PROJECT_TOML_CONTENTS`) and without the manifest cell (`PLUTO_MANIFEST_TOML_CONTENTS`). The project cell lists the packages of the notebook's `using` lines, and its `[compat]` holds Smore.jl to the same bound as `Project.toml`. When that bound changes, change it in all five project cells. Opening a file under `examples/` in Pluto rewrites it with a manifest cell: work on a copy.
- CI's docs job runs `docs/render_notebooks.jl` on every push and pull request, before `docs/make.jl`. It fails when a cell errors, so every notebook runs on each build and the published copies match the notebooks. After TagBot makes a release, the `notebook-assets` job in `TagBot.yml` renders the notebooks at that tag and attaches the HTML files to the release.
- Do not commit `docs/src/rendered/`. To build the docs locally, run `docs/render_notebooks.jl` first: `docs/make.jl` stops when a copy is missing, or when a notebook's hash differs from the one in `docs/src/rendered/versions.toml`.
- After adding, removing or retitling a notebook, update the doctests in the docstrings of `ExampleInfo` (it pins the first notebook), `ExampleList` and `list_examples`, the table in `README.md`, `pages` in `docs/make.jl`, and the tables in `docs/src/index.md` and `docs/src/man/running.md`. The steps are in `docs/src/dev/architecture.md`, section "Adding a notebook".
- The architecture page is hidden from the sidebar below the Dev depth by the default `gates` keyword of `tierAssets`, `["dev/architecture" => :dev]`, which hides every sidebar link whose URL contains `/dev/architecture`, except the link to the page being read. A further Dev-only page needs its own entry in `gates` in `docs/make.jl`; without one it shows at every depth. Gate pages, not the `dev` directory: the development version of the site is deployed under `<root>/dev/`, so `"dev" => :dev` would match every link of that version.
- Do not add copies of the selector's files (`tiers.css`, `tiers.js`, a tier-order check) to this repository. A change to the selector is made in DocumenterTiers.jl.
- `docs/Manifest.toml`, `Manifest.toml`, `docs/build/`, `docs/src/rendered/`, `docs/src/assets/tiers.css` and `docs/src/assets/tiers.js` are git-ignored. Do not commit them.

## Conventions

- Function names in this package are `snake_case` (`run_example`, `list_examples`); internal helpers start with an underscore (`_example_title`). The other Smore packages use `camelCase` for functions. Do not rename either: both are exported API.
- Types are `PascalCase`; files are `snake_case.jl`.
- Documentation follows the tiered format: `!!! tierbrief`, `!!! tierfull`, then the code, then `!!! tierdev`, in that order within a section, and never a code block inside a tier block. `tierAssets` in `docs/make.jl` warns during the build when the order is wrong.
- Tier blocks go on the pages under `docs/src/` only, never in a docstring: the REPL prints them literally. A docstring runs signature, summary, arguments, return value, `# Examples`, then `# Extended help`, which `?name` leaves out and `??name` shows. Notes for maintainers go under `## Developer notes` inside the extended help.
- Terms: "complex model (CM)", "surrogate model (SM)", "CM parameter set", "prior range", "confidence interval (CI)" with "open" or "bounded" sides. Package names carry ".jl" in prose.

## Sharp edges

- The notebooks do not run in the SmoreExamples.jl project. `run_example` passes Pluto a startup expression that activates it, but Pluto's package manager then switches the notebook process to the environment in the notebook's project cell. This is why the notebooks can load Plots.jl, which is in `[extras]` and `[compat]` of `Project.toml` but not in `[deps]`. The Smore.jl version a notebook runs with is limited by the `[compat]` in its project cell, not by `Project.toml`, so the two have to match.
- `Pkg.develop(PackageSpec(path=pwd()))` on Julia 1.11 or later adds a `[sources]` section with an absolute path to `docs/Project.toml`. Restore the file (`git checkout docs/Project.toml`) before committing.
- `run_example` does not check `name`. A name that is not a bundled file, including one without `.jl`, fails inside Pluto with a `SystemError`.
- `run_example` skips notebooks that already exist in `dir`, so a user's folder keeps an old copy after the package is updated.
- The notebooks call one internal SmoreBase.jl function, `SmoreBase._evaluate`, and the two custom-data notebooks add methods to underscore-prefixed SmoreBase.jl functions (`_sliceCmParamSet`, `_times`, `_mean`, `_sd`, `_cov`). A SmoreBase.jl release can break them without a breaking version number. `docs/render_notebooks.jl` is the check.
- The sensitivity numbers in `logistic_growth_pipeline.jl` change between runs: the `rng` passed to `runSensitivity` seeds the SM parameter draws only.
- Rendered notebooks under `docs/build/rendered/` are standalone Pluto exports. They are not Documenter pages and do not load `tiers.css` or `tiers.js`.
