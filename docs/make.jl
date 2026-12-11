using Documenter, MinimalPerfectHash

makedocs(;
    modules=[MinimalPerfectHash],
    doctest=true,
    sitename="MinimalPerfectHash.jl",
    format=Documenter.HTML(prettyurls=!("local" in ARGS)),
    authors="Kyungmin Lee",
    checkdocs=:all,
    pages=[
        "Home" => "index.md",
    ],
)

if !("local" in ARGS)
    deploydocs(;
        repo="github.com/kyungminlee/MinimalPerfectHash.jl.git",
        devbranch="main",
    )
end
