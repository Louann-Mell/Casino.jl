try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% code id=e3a62e
using Casino
using WGLMakie

#%% code id=652d8d
numeros_roue = [
    0, 32, 15, 19, 4, 21, 2, 25, 17,
    34, 6, 27, 13, 36, 11, 30, 8, 23,
    10, 5, 24, 16, 33, 1, 20, 14, 31,
    9, 22, 18, 29, 7, 28, 12, 35, 3, 26
]

couleurs_roue = [
    n == 0 ? :green :
    n in Casino.RougeNumbers ? :red : :black
    for n in numeros_roue
]

#%% code id=0f2c84
# ==========================================
# PALETTE DE COULEURS
# ==========================================

const FOND = "#101D16"
const DORE = "#D9B66D"
const ROUGE = "#AD2029"
const NOIR = "#080808"
const VERT = "#254D37"
const BOIS = "#503220"


# ==========================================
# 1. DESSIN DE LA ROUE
# ==========================================

function dessiner_roue!(ax)

    numeros = [
        0, 32, 15, 19, 4, 21, 2, 25, 17,
        34, 6, 27, 13, 36, 11, 30, 8, 23,
        10, 5, 24, 16, 33, 1, 20, 14, 31,
        9, 22, 18, 29, 7, 28, 12, 35, 3, 26
    ]

    angle_secteur = 2π / 37

    # Fonction pour dessiner un disque
    function disque(rayon, couleur)

        theta = range(0, 2π, length = 200)

        points = [
            Point2f(rayon*cos(t), rayon*sin(t))
            for t in theta
        ]

        poly!(
            ax,
            points,
            color = couleur,
            strokecolor = DORE,
            strokewidth = 2
        )
    end

    # Contour extérieur
    disque(1.0, BOIS)

    # Dessin des 37 cases
    for (i, numero) in enumerate(numeros)

        angle_centre = π/2 - (i-1)*angle_secteur

        theta = range(
            angle_centre - angle_secteur/2,
            angle_centre + angle_secteur/2,
            length = 20
        )

        couleur_case = if numero == 0
            "#19854D"
        elseif numero in Casino.RougeNumbers
            ROUGE
        else
            NOIR
        end

        points_ext = [
            Point2f(0.94*cos(t), 0.94*sin(t))
            for t in theta
        ]

        points_int = [
            Point2f(0.70*cos(t), 0.70*sin(t))
            for t in reverse(theta)
        ]

        poly!(
            ax,
            vcat(points_ext, points_int),
            color = couleur_case,
            strokecolor = DORE,
            strokewidth = 1
        )

        text!(
            ax,
            0.82*cos(angle_centre),
            0.82*sin(angle_centre),
            text = string(numero),
            fontsize = 15,
            color = :white,
            align = (:center, :center)
        )
    end

    # Centre en bois
    disque(0.70, BOIS)
    disque(0.50, "#241B13")

    # Poignées dorées
    lines!(
        ax,
        [-0.38, 0.38],
        [0.0, 0.0],
        color = DORE,
        linewidth = 12
    )

    lines!(
        ax,
        [0.0, 0.0],
        [-0.38, 0.38],
        color = DORE,
        linewidth = 12
    )

    disque(0.10, DORE)

    return numeros
end


# ==========================================
# 2. TABLE DE JEU
# ==========================================

function table_roulette!(fig, capital_initial::Real = 0.0)

    # Initialisation du joueur
    roulette = RouletteGame()
    joueur = RouletteGamer(capital_initial)

    # Variables interactives
    obs_capital = Observable(joueur.capital)
    obs_numero = Observable("--")
    partie_commencee = Observable(capital_initial > 0)
    obs_couleur_message = Observable("#FFFFFF")
    obs_message = Observable(partie_commencee[] ? "Choisissez votre pari." : "Saisissez votre capital pour commencer.")
    obs_selection = Observable("Aucun pari sélectionné")

    obs_pari = Observable{Union{Nothing, Casino.BetType}}(nothing)

    obs_historique = Observable([joueur.capital])
    obs_bille = Observable(Point2f[])

    # ======================================
    # TITRE
    # ======================================

    Makie.Label(
        fig[1, 1:2],
        "CASINO ROYALE",
        fontsize = 35,
        color = DORE,
        font = :bold
    )

    # Saisie du capital dans la même figure
    demarrage = fig[2, 1:2] = GridLayout()
    Makie.Label(demarrage[1, 1], "Capital initial (€)", color = :white, fontsize = 20)
    saisie_capital = Makie.Textbox(demarrage[1, 2],
        placeholder = "Votre capital", width = 220, height = 45,
        reset_on_defocus = false, textcolor = :white,
        textcolor_placeholder = :gray, fontsize = 20)
    btn_commencer = Makie.Button(demarrage[1, 3],
        label = "Commencer la partie", buttoncolor = DORE,
        labelcolor = :black, width = 250, height = 45)

    on(btn_commencer.clicks) do _
        if partie_commencee[] && joueur.capital > 0
            obs_couleur_message[] = "#FFB454"
            obs_message[] = "La partie est déjà commencée."
            return
        end
        capital = tryparse(Float64, replace(strip(saisie_capital.displayed_string[]), "," => "."))
        if capital === nothing || !isfinite(capital) || capital <= 0
            obs_couleur_message[] = "#FFB454"
            obs_message[] = "Saisissez un capital strictement positif."
            return
        end
        joueur.capital = capital
        empty!(joueur.results)
        obs_numero[] = "--"
        obs_bille[] = Point2f[]
        obs_pari[] = nothing
        obs_selection[] = "Aucun pari sélectionné"
        obs_capital[] = capital
        obs_historique[] = [capital]
        partie_commencee[] = true
        obs_couleur_message[] = "#FFFFFF"
        obs_message[] = "Partie commencée ! Choisissez votre pari."
    end

    # ======================================
    # PANNEAU GAUCHE
    # ======================================

    gauche = fig[3, 1] = GridLayout()

    ax_roue = Axis(
        gauche[1, 1],
        aspect = DataAspect(),
        backgroundcolor = FOND,
        width = 480,
        height = 480
    )

    hidedecorations!(ax_roue)
    hidespines!(ax_roue)

    limits!(ax_roue, -1.08, 1.08, -1.08, 1.08)

    # Dessin de la roue
    numeros_roue = dessiner_roue!(ax_roue)

    # Bille
    scatter!(
        ax_roue,
        obs_bille,
        color = :white,
        markersize = 13,
        strokecolor = DORE,
        strokewidth = 1
    )

    Makie.Label(
        gauche[2, 1],
        "Dernier numéro tiré",
        fontsize = 20,
        color = :white
    )

    Makie.Label(
        gauche[3, 1],
        obs_numero,
        fontsize = 35,
        color = DORE
    )

    # ======================================
    # PANNEAU DROIT
    # ======================================

    droite = fig[3, 2] = GridLayout()

    Makie.Label(
        droite[1, 1:2],
        "Capital disponible",
        fontsize = 20,
        color = :white,
        halign = :left
    )

    Makie.Label(
        droite[2, 1:2],
        @lift("$(round($(obs_capital), digits=2)) €"),
        fontsize = 32,
        color = DORE,
        halign = :left
    )

    # Saisie de la mise
    Makie.Label(
        droite[3, 1:2],
        "Votre mise (€)",
        fontsize = 20,
        color = :white,
        halign = :left
    )

    saisie_mise = Makie.Textbox(
        droite[4, 1:2],
        placeholder = "Saisissez votre mise",
        textcolor = :white,
        textcolor_placeholder = :gray,
        reset_on_defocus = false,
        fontsize = 20,
        width = 450,
        height = 45
    )

    Makie.Label(
        droite[5, 1:2],
        "Type de pari",
        fontsize = 20,
        color = :white,
        halign = :left
    )

    # ======================================
    # BOUTONS DE PARIS
    # ======================================

    btn_rouge = Makie.Button(
        droite[6, 1],
        label = "Rouge",
        buttoncolor = ROUGE,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_noir = Makie.Button(
        droite[6, 2],
        label = "Noir",
        buttoncolor = NOIR,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_pair = Makie.Button(
        droite[7, 1],
        label = "Pair",
        buttoncolor = VERT,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_impair = Makie.Button(
        droite[7, 2],
        label = "Impair",
        buttoncolor = VERT,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_manque = Makie.Button(
        droite[8, 1],
        label = "Manque",
        buttoncolor = VERT,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_passe = Makie.Button(
        droite[8, 2],
        label = "Passe",
        buttoncolor = VERT,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    btn_numero = Makie.Button(
        droite[9, 1],
        label = "Numéro",
        buttoncolor = VERT,
        labelcolor = :white,
        width = 220,
        height = 45,
        fontsize = 20
    )

    saisie_numero = Makie.Textbox(
        droite[9, 2],
        placeholder = "0 à 36",
        textcolor = :white,
        textcolor_placeholder = :gray,
        reset_on_defocus = false,
        fontsize = 20,
        width = 220,
        height = 45
    )

    # Pari actuellement sélectionné
    Makie.Label(
        droite[10, 1:2],
        obs_selection,
        fontsize = 17,
        color = DORE
    )

    # Bouton de lancement
    btn_lancer = Makie.Button(
        droite[11, 1:2],
        label = "LANCER LA ROULETTE",
        buttoncolor = DORE,
        labelcolor = :black,
        fontsize = 22,
        width = 450,
        height = 55
    )

    # Message du résultat
    Makie.Label(
        droite[12, 1:2],
        obs_message,
        fontsize = 17,
        color = obs_couleur_message
    )

    # ======================================
    # SELECTION DES PARIS
    # ======================================

    boutons_paris = [
        (btn_rouge, Casino.RougeBet, "Rouge", ROUGE),
        (btn_noir, Casino.NoirBet, "Noir", NOIR),
        (btn_pair, Casino.PairBet, "Pair", VERT),
        (btn_impair, Casino.ImpairBet, "Impair", VERT),
        (btn_manque, Casino.ManqueBet, "Manque", VERT),
        (btn_passe, Casino.PasseBet, "Passe", VERT),
        (btn_numero, Casino.NumeroBet, "Numéro", VERT)
    ]

    for (bouton, type_pari, nom, couleur) in boutons_paris

        on(bouton.clicks) do _

            if partie_commencee[] && joueur.capital <= 0
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Partie terminée ! Saisissez un nouveau capital."
                return
            end

            obs_pari[] = type_pari
            obs_selection[] = "Pari sélectionné : $nom"


        end
    end

    # ======================================
    # LANCEMENT DE LA ROULETTE
    # ======================================

    on(btn_lancer.clicks) do _

        try

            if !partie_commencee[]
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Commencez la partie avec votre capital initial."
                return
            end

            if joueur.capital <= 0
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Partie terminée ! Saisissez un nouveau capital."
                return
            end

            type_pari = obs_pari[]

            if type_pari === nothing
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Sélectionnez un pari."
                return
            end

            # Récupération de la mise
            texte = strip(saisie_mise.displayed_string[])
            texte = replace(texte, "," => ".")

            mise = tryparse(Float64, texte)

            if mise === nothing || !isfinite(mise) || mise <= 0
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Mise invalide."
                return
            end

            if mise > joueur.capital
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Capital insuffisant."
                return
            end

            # Vérification du numéro
            numero = 0

            if type_pari == Casino.NumeroBet

                numero = tryparse(
                    Int,
                    strip(saisie_numero.displayed_string[])
                )

                if numero === nothing || !(0 <= numero <= 36)
                    obs_couleur_message[] = "#FFB454"
                    obs_message[] = "Choisissez un numéro de 0 à 36."
                    return
                end
            end

            # Création du pari
            pari = Pari(numero, type_pari, mise)

            # Appel de la logique du package
            resultat = bet!(roulette, joueur, pari)

            if resultat === nothing
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Pari invalide."
                return
            end

            # Actualisation du capital
            obs_capital[] = joueur.capital

            # Actualisation du numéro
            obs_numero[] = string(resultat.numero)

            # Position de la bille
            indice = findfirst(
                ==(resultat.numero),
                numeros_roue
            )

            angle_bille = π/2 - (indice-1)*(2π/37)

            obs_bille[] = [
                Point2f(
                    0.91*cos(angle_bille),
                    0.91*sin(angle_bille)
                )
            ]

            # Résultat du pari
            if resultat.gain > 0

                gain_net = round(
                    resultat.gain - mise,
                    digits = 2
                )

                obs_couleur_message[] = "#72D99A"

                obs_message[] = "Gagné ! Bénéfice : $gain_net €"

            else

                obs_couleur_message[] = "#FF7373"

                obs_message[] = "Perdu ! Perte : $mise €"

            end

            # Historique du capital
            push!(obs_historique[], joueur.capital)
            notify(obs_historique)

            if joueur.capital <= 0
                obs_couleur_message[] = "#FFB454"
                obs_message[] = "Partie terminée ! Capital épuisé.\nSaisissez un nouveau capital pour rejouer."
            end

        catch e

            obs_couleur_message[] = "#FFB454"

            obs_message[] = "Erreur : $(sprint(showerror, e))"

        end
    end

    # ======================================
    # GRAPHIQUE DE L'EVOLUTION DU CAPITAL
    # ======================================

    ax_capital = Axis(
        fig[4, 1:2],
        title = "ÉVOLUTION DU CAPITAL",
        titlecolor = DORE,
        xlabel = "Nombre de paris",
        ylabel = "Capital (€)",
        backgroundcolor = FOND,
        xlabelcolor = :white,
        ylabelcolor = :white,
        xticklabelcolor = :white,
        yticklabelcolor = :white,
        xgridcolor = (:white, 0.10),
        ygridcolor = (:white, 0.10),
        height = 220
    )

    # Un point par pari, en commençant au capital initial (pari 0).
    points_capital = lift(obs_historique) do historique
        [Point2f(i - 1, capital) for (i, capital) in enumerate(historique)]
    end

    capital_reference = lift(h -> [first(h)], obs_historique)
    hlines!(ax_capital, capital_reference, color = :gray, linestyle = :dash)
    lines!(ax_capital, points_capital, color = DORE, linewidth = 3)
    scatter!(ax_capital, points_capital, color = DORE, markersize = 9)

    # Adapter les axes à chaque nouveau résultat ou redémarrage.
    function actualiser_axes(historique)
        xlims!(ax_capital, -0.2, max(1, length(historique) - 1) + 0.2)
        ylims!(ax_capital, 0, max(1.0, maximum(historique) * 1.15))
        ax_capital.xticks[] = collect(0:max(1, length(historique) - 1))
        if length(historique) > 15
            ax_capital.xticks[] = collect(0:ceil(Int, (length(historique)-1)/10):length(historique)-1)
        end
    end
    on(actualiser_axes, obs_historique)
    actualiser_axes(obs_historique[])

    # ======================================
    # DIMENSIONS ET ESPACEMENTS
    # ======================================

    colsize!(fig.layout, 1, Relative(0.5))
    colsize!(fig.layout, 2, Relative(0.5))

    colsize!(droite, 1, Fixed(220))
    colsize!(droite, 2, Fixed(220))

    colgap!(fig.layout, 30)
    rowgap!(fig.layout, 20)

    colgap!(droite, 10)
    rowgap!(droite, 8)
    rowgap!(gauche, 10)

    return fig
end


# ==========================================
# 3. ECRAN DE DEMARRAGE
# ==========================================

function accueil_roulette()
    fig = Figure(size = (1200, 1200), backgroundcolor = FOND, figure_padding = 30)
    table_roulette!(fig, 0.0)
    return fig
end

#%% code id=363994
WGLMakie.activate!()
fig_accueil = accueil_roulette()

display(fig_accueil)

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 84a3b5e3-bc03-4bd5-a1f0-a552ef277c59
#   format = 2
# ╚═╡
