try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% code id=812f6f
import Casino
using Casino

import WGLMakie
using WGLMakie
import WGLMakie.Makie

WGLMakie.activate!()

#%% code id=3046d9
function charger_interface(fichier)

    code = read(fichier, String)

    cellules = split(code, r"(?m)^#+%%[^\n]*\n")

    for cellule in cellules[2:end]

        texte = strip(cellule)

        startswith(texte, "@md") && continue
        startswith(texte, "import Pkg") && continue
        startswith(texte, "WGLMakie.activate!()") && continue

        include_string(@__MODULE__, texte, fichier)

    end
end

#%% code id=8fb996
charger_interface("notebooks/roulette.jl")
charger_interface("notebooks/craps.jl")
charger_interface("notebooks/yams.jl")

#%% code id=f4b31b
# PALETTE DE COULEURS

const ACCUEIL_FOND = "#101D16"
const ACCUEIL_DORE = "#D9B66D"
const ACCUEIL_VERT = "#254D37"

#%% code id=be272f
function accueil_casino()

    fig = Figure(
        size = (1400, 900),
        backgroundcolor = ACCUEIL_FOND,
        figure_padding = 40
    )

    Makie.Label(
        fig[1, 1:3],
        "♠    ♥    ♣    ♦",
        fontsize = 50,
        color = ACCUEIL_DORE
    )

    Makie.Label(
        fig[2, 1:3],
        "CASINO ROYALE",
        fontsize = 65,
        color = ACCUEIL_DORE,
        font = :bold
    )

    Makie.Label(
        fig[3, 1:3],
        "Bienvenue dans notre casino virtuel",
        fontsize = 28,
        color = :white
    )

    Makie.Label(
        fig[4, 1:3],
        "CHOISISSEZ VOTRE JEU",
        fontsize = 25,
        color = ACCUEIL_DORE
    )

    noms = ["ROULETTE", "CRAPS", "YAMS"]

    symboles = ["◉", "⚄ ⚂", "⚀ ⚄ ⚅"]

    descriptions = [
        "37 numéros\nLa roue du hasard",
        "Deux dés\nLe jeu des paris",
        "Cinq dés\nLe jeu des combinaisons"
    ]

    fonctions = [
        () -> accueil_roulette(),
        () -> craps_app(),
        () -> lancer_interface_yams(100.0)
    ]

    for i in 1:3

        panneau = fig[5, i] = GridLayout()

        Box(
            panneau[1:4, 1],
            color = ACCUEIL_VERT,
            strokecolor = ACCUEIL_DORE,
            strokewidth = 2,
            cornerradius = 15
        )

        Makie.Label(
            panneau[1, 1],
            symboles[i],
            fontsize = 65,
            color = ACCUEIL_DORE
        )

        Makie.Label(
            panneau[2, 1],
            noms[i],
            fontsize = 32,
            font = :bold,
            color = ACCUEIL_DORE
        )

        Makie.Label(
            panneau[3, 1],
            descriptions[i],
            fontsize = 20,
            color = :white
        )

        bouton = Makie.Button(
            panneau[4, 1],
            label = "JOUER",
            buttoncolor = ACCUEIL_DORE,
            labelcolor = :black,
            fontsize = 22,
            width = 250,
            height = 60
        )

        on(bouton.clicks) do _
    
        @async begin
    
            fig_jeu = fonctions[i]()
    
            # Récupération des dimensions de l'interface
            nb_lignes, nb_colonnes = size(fig_jeu.layout)
    
            # Création du bouton de retour
            btn_retour = Makie.Button(
                fig_jeu[nb_lignes + 1, 1:nb_colonnes],
                label = "← RETOUR À L'ACCUEIL",
                buttoncolor = ACCUEIL_DORE,
                labelcolor = :black,
                fontsize = 20,
                width = 300,
                height = 50
            )
    
            # Action du bouton de retour
            on(btn_retour.clicks) do _
    
                @async begin
    
                    display(accueil_casino())
    
                end
    
            end
    
            # Affichage du jeu
            display(fig_jeu)
    
        end
    
    end
        rowgap!(panneau, 20)

    end

    Makie.Label(
        fig[6, 1:3],
        "Université Grenoble Alpes",
        fontsize = 20,
        color = ACCUEIL_DORE
    )

    Makie.Label(
        fig[7, 1:3],
        "Master 1 MIASHS | Logiciels spécialisés",
        fontsize = 17,
        color = :white
    )
    
    Makie.Label(
        fig[8, 1:3],
        "RÉALISÉ PAR",
        fontsize = 20,
        color = ACCUEIL_DORE,
        font = :bold
    )
    
    Makie.Label(
        fig[9, 1:3],
        "Lore IGOUWE |  Louann MELLINO  |  Noe DESSANLIS",
        fontsize = 18,
        color = :white
    )

    rowgap!(fig.layout, 25)
    colgap!(fig.layout, 30)

    return fig

end

#%% code id=f4d8ed
WGLMakie.activate!()
Makie.inline!(true)

fig_casino = accueil_casino()

display(fig_casino)

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 5b2c2afe-4bbf-40a0-a54e-9699071a2b7c
#   format = 2
# ╚═╡
