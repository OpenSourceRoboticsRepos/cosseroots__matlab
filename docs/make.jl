using Boyer2021
using Documenter

DocMeta.setdocmeta!(Boyer2021, :DocTestSetup, :(using Boyer2021); recursive=true)

makedocs(;
    modules=[Boyer2021],
    authors="Philipp Tempel <git@philipptempel.me> and contributors",
    repo="https://gitlab.com/philipptempel/Boyer2021.jl/blob/{commit}{path}#{line}",
    sitename="Boyer2021.jl",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        canonical="https://philipptempel.gitlab.io/Boyer2021.jl",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)
