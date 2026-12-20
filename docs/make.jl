using SmoreExamples
using Documenter
using DocumenterTiers
import Markdown, SHA, TOML

# The pages under docs/src/examples/ call this from an `@eval` block, below
# their link to the notebook's rendered copy (docs/src/rendered/*.html, made by
# docs/render_notebooks.jl, which CI runs before this file). It returns a
# sentence with the versions that made the copy, and stops the build if the
# notebook has changed since. The link itself is written in the page, because Documenter does not
# rewrite relative links that come out of an `@eval` block.
function rendered_notebook_note(file)
    rendered = joinpath(@__DIR__, "src", "rendered")
    html = replace(file, r"\.jl$" => ".html")
    versions = TOML.parsefile(joinpath(rendered, "versions.toml"))
    redo = "run `julia --project=. docs/render_notebooks.jl $file` first"
    (haskey(versions, file) && isfile(joinpath(rendered, html))) ||
        error("no rendered copy of $file: $redo")
    v = versions[file]
    # Same hash as `notebook_sha256` in docs/render_notebooks.jl.
    source = joinpath(pkgdir(SmoreExamples), "examples", file)
    sha = bytes2hex(SHA.sha256(replace(read(source, String), "\r\n" => "\n")))
    sha == v["source_sha256"] ||
        error("examples/$file has changed since its rendered copy was made: $redo")
    return Markdown.parse("""
    The rendered notebook is a static page with every cell and its output,
    made on $(v["rendered"]) by running `$file` with
    Smore v$(v["Smore"]) (SmoreBase v$(v["SmoreBase"]),
    SmoreFit v$(v["SmoreFit"]), SmoreGSA v$(v["SmoreGSA"])),
    Plots v$(v["Plots"]), Distributions v$(v["Distributions"]),
    Pluto v$(v["Pluto"]) and Julia v$(v["julia"]).
    """)
end

DocMeta.setdocmeta!(SmoreExamples, :DocTestSetup, :(using SmoreExamples); recursive=true)

makedocs(;
    modules=[SmoreExamples],
    authors="Daniel Bergman <danielrbergman@gmail.com> and contributors",
    sitename="SmoreExamples.jl",
    # Named here rather than read from the git origin, so a checkout whose origin is not
    # GitHub (a local clone, a fork) still builds.
    repo=Remotes.GitHub("drbergman-lab", "SmoreExamples.jl"),
    format=Documenter.HTML(;
        canonical="https://drbergman-lab.github.io/SmoreExamples.jl",
        edit_link="main",
        assets=tierAssets(@__DIR__),   # also checks the tier blocks of every page
    ),
    pages=[
        "Home" => "index.md",
        "Manual" => [
            "Running the notebooks" => "man/running.md",
            "Notebooks" => [
                "Logistic growth pipeline" => "examples/logistic_growth_pipeline.md",
                "Non-identifiability" => "examples/nonidentifiability.md",
                "CM posterior pipeline" => "examples/cm_posterior_pipeline.md",
                "Custom CM data" => "examples/single_obs_custom_data.md",
                "Custom loss" => "examples/replicate_runs_custom_loss.md",
            ],
        ],
        "API reference" => "api.md",
        "Developers" => [
            "Architecture" => "dev/architecture.md",
        ],
    ],
    checkdocs=:exports,
)

deploydocs(;
    repo="github.com/drbergman-lab/SmoreExamples.jl",
    devbranch="main",
    push_preview=true,   # a pull request from a branch of this repository gets a preview site
)
