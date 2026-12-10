try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% code id=e0c103
using WGLMakie

WGLMakie.activate!()

#%% code id=e0e63d
using Casino

#%% code id=fc8f74
function lancer_casino()
    fig_menu = Figure(size = (650, 480))
    grille = fig_menu[1, 1] = GridLayout()

    # En-tête
    Makie.Label(grille[1, 1:3], "CASINO JULIA", fontsize = 32, font = :bold, color = :goldenrod)
    Makie.Label(grille[2, 1:3], "Choisissez votre table de jeu", fontsize = 16, color = :gray40)
    Makie.Label(grille[3, 1:3], "", height = 10)

    # Capital de départ
    Makie.Label(grille[4, 1], "Capital de départ :", halign = :right, fontsize = 16)
    slider_capital = Makie.Slider(grille[4, 2], range = 50:50:1000, startvalue = 100, width = 200)
    Makie.Label(grille[4, 3], lift(x -> "$x €", slider_capital.value), halign = :left, fontsize = 16, font = :bold)
    Makie.Label(grille[5, 1:3], "", height = 15)

    # Boutons des 3 jeux
    btn_yams = Makie.Button(grille[6, 1:3], label = "Jouer au Yams", 
                            fontsize = 20, height = 55, width = 320, buttoncolor = :lightblue)
    btn_roulette = Makie.Button(grille[7, 1:3], label = "Jouer à la Roulette", 
                                fontsize = 20, height = 55, width = 320, buttoncolor = :lightgreen)
    btn_craps = Makie.Button(grille[8, 1:3], label = "Jouer au Craps", 
                             fontsize = 20, height = 55, width = 320, buttoncolor = :moccasin)

    obs_statut = Observable("")
    Makie.Label(grille[9, 1:3], obs_statut, fontsize = 14, color = :crimson)

    # Callbacks compatibles WGLMakie
    on(btn_yams.clicks) do _
        try
            capital = Float64(slider_capital.value[])
            obs_statut[] = "Lancement du Yams..."
            fig_yams = Base.invokelatest(lancer_interface_yams, capital)
            display(fig_yams)
        catch e
            obs_statut[] = "Erreur Yams : $(e)"
        end
    end

    on(btn_roulette.clicks) do _
        try
            capital = Float64(slider_capital.value[])
            obs_statut[] = "Lancement de la Roulette..."
            fig_roulette = Base.invokelatest(lancer_interface_roulette, capital)
            display(fig_roulette)
        catch e
            obs_statut[] = "Erreur Roulette : $(e)"
        end
    end

    on(btn_craps.clicks) do _
        try
            capital = Float64(slider_capital.value[])
            obs_statut[] = "Lancement du Craps..."
            fig_craps = Base.invokelatest(lancer_interface_craps, capital)
            display(fig_craps)
        catch e
            obs_statut[] = "Erreur Craps : $(e)"
        end
    end

    return fig_menu
end

#%% code id=b24527
display(lancer_casino())

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = b611be07-bce0-4286-bdef-c1cb8bf2925c
# ╚═╡
