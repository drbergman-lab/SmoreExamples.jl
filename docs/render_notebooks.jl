# Runs the bundled notebooks without a browser and writes one static HTML file
# per notebook to docs/src/rendered/, plus docs/src/rendered/versions.toml with
# the package versions that produced each file. The example pages link the HTML
# files and read versions.toml. versions.toml also holds a hash of each
# notebook, which docs/make.jl checks so that a rendered copy cannot go stale.
#
# docs/make.jl does NOT run this: the five notebooks take about two minutes
# with every package already installed, and Pluto installs each notebook's
# packages from the registries while it runs. Run it by hand when a notebook or
# a Smore package changes, then commit the output:
#
#     julia --project=. docs/render_notebooks.jl                       # all
#     julia --project=. docs/render_notebooks.jl nonidentifiability.jl # one
#
# Run from the repository root with the package's own project (it has Pluto).
# The BergmanLabRegistry must be installed, because Pluto's package manager
# installs Smore for the notebook process.

import Pluto
import SHA
import TOML
using Dates
using SmoreExamples

const RENDER_OUT = joinpath(@__DIR__, "src", "rendered")
const RENDER_VERSIONS = joinpath(RENDER_OUT, "versions.toml")
const RENDER_PACKAGES = ["Smore", "SmoreBase", "SmoreFit", "SmoreGSA", "Plots", "Distributions"]

# Hash of a notebook's text with line endings normalized. docs/make.jl computes
# the same hash and stops the build when a notebook has changed since its
# rendered copy was made. Keep the two definitions identical.
notebook_sha256(path) = bytes2hex(SHA.sha256(replace(read(path, String), "\r\n" => "\n")))

function render_notebook(session, file)
    src = joinpath(SmoreExamples.examplesdir(), file)
    isfile(src) || error("no bundled notebook named $file")

    # Pluto writes the resolved environment back into the notebook file, so run
    # a copy and leave examples/ untouched.
    work = mktempdir(; prefix = "SmoreExamples_render_")
    path = joinpath(work, file)
    cp(src, path)
    chmod(path, 0o644)

    t0 = time()
    notebook = Pluto.SessionActions.open(session, path; run_async = false)
    seconds = round(Int, time() - t0)

    failed = [c for c in notebook.cells if c.errored]
    if !isempty(failed)
        Pluto.SessionActions.shutdown(session, notebook; async = false)
        error("$file: $(length(failed)) cell(s) errored; first one:\n$(first(failed).code)")
    end

    pkgs = RENDER_PACKAGES
    versions = Pluto.WorkspaceManager.eval_fetch_in_workspace((session, notebook), quote
        Dict(string(nameof(m)) => string(pkgversion(m))
             for m in values(Base.loaded_modules) if string(nameof(m)) in $pkgs)
    end)

    # No "run on Binder" button: Smore comes from the BergmanLabRegistry, which
    # a Binder session would not have installed. The notebooks have no
    # frontmatter, so the page title is set here.
    title = SmoreExamples._example_title(src)
    escaped = replace(title, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")
    # The exported state includes `notebook.path`, which here is the temporary
    # copy (a per-user folder on this computer). Export under the bare file name
    # so the committed HTML carries no machine-specific path.
    html = try
        notebook.path = file
        Pluto.generate_html(notebook; binder_url_js = "undefined",
                            header_html = "<title>$escaped · SmoreExamples.jl</title>")
    finally
        notebook.path = path
    end
    Pluto.SessionActions.shutdown(session, notebook; async = false)

    out = joinpath(RENDER_OUT, replace(file, r"\.jl$" => ".html"))
    write(out, html)

    info = Dict{String, Any}(
        "source_sha256" => notebook_sha256(src),
        "rendered" => string(today()),
        "seconds" => seconds,
        "julia" => string(VERSION),
        "Pluto" => string(pkgversion(Pluto)),
    )
    merge!(info, versions)
    @info "rendered $file" seconds size_KiB = round(Int, filesize(out) / 1024) versions
    return info
end

function render_notebooks(files)
    mkpath(RENDER_OUT)
    all_info = isfile(RENDER_VERSIONS) ? TOML.parsefile(RENDER_VERSIONS) : Dict{String, Any}()
    session = Pluto.ServerSession()
    for file in files
        all_info[file] = render_notebook(session, file)
        # Written after every notebook, so an error later keeps what is done.
        open(RENDER_VERSIONS, "w") do io
            println(io, "# Written by docs/render_notebooks.jl. Do not edit by hand.")
            TOML.print(io, all_info; sorted = true)
        end
    end
    return all_info
end

render_notebooks(isempty(ARGS) ? [e.file for e in list_examples()] : ARGS)
