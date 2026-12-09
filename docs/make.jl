using Documenter, MinimalPerfectHash

makedocs(;
    modules=[MinimalPerfectHash],
    doctest=true,
    sitename="MinimalPerfectHash.jl",
    format=Documenter.HTML(),
    authors="Kyungmin Lee",
    warnonly=[:missing_docs],
    checkdocs=:all,
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/kyungminlee/MinimalPerfectHash.jl",
    devbranch="main",
)
