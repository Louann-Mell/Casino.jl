try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% code id=e3a62e
using Casino

using WGLMakie

#%% code id=652d8d
Pkg.activate("WGLMakie")


fig = Figure(size = (500, 300))
    ax = Axis(fig[1, 1], title = "Ma première roulette")

    scatter!(ax, [1, 2, 3], [2, 1, 3],
             markersize = 25)

    display(fig)

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 84a3b5e3-bc03-4bd5-a1f0-a552ef277c59
#   format = 2
# ╚═╡
