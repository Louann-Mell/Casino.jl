mutable struct CrapsGamer <: AbstractGamer
    capital :: Int
    bet :: Int
end

mutable struct ResultatCraps <: AbstractGame
    gain::Int
    sumd::Int 
    res::String 
end

struct CrapsGame <: AbstractGame 
end


function Base.rand(craps:: CrapsGame)
dice=rand(1:6, 2)
 return dice[1] + dice[2]
return sumd
end

#function lanceurcraps(craps::CrapsGame)
#b=rand(craps)
#return b
#end

#a prends le 1er lancer de des
#b prends tous les lancers sur le point
#pari le plus general du craps (facile de gagner)
function passline(craps::CrapsGame, gamer:: AbstractGamer,opt::Int)
a=rand(craps)
res="null"
if(a==7) || (a==11)
    #gagné
    #ResultatCraps.sumd=a
    gamer.capital = gamer.capital + gamer.bet #puisqu'on a pas enlevé la mise avant
    gain=gamer.bet
    res="gagné"
elseif (a==2)|| (a==3)||(a==12)
    #perdu
    gamer.capital= gamer.capital - gamer.bet
    gain=-gamer.bet
    res="perdu"
else
    #jeu sur le point
    res="neutre"  #sans ca la fonction beugue
    point=a
    if(opt=1)
        #come()
    elseif (opt=2) 
        #dontcome()
    else 

    b=rand(craps)
    while (b!=7) & (b!=point)
       b=rand(craps)
    end
        if(b==point)
        res="gagne au point"
        gamer.capital=gamer.capital+gamer.bet
        gain=gamer.bet
        #gagné  #joueur reprends sa mise donc pas de changement de capital 
        else 
        #perdu 7 qui prend
        gamer.capital=gamer.capital-gamer.bet
        gain=-gamer.bet
        res="perdu"
        end
    end
end
resultatc=ResultatCraps(gain, a, res)
return gamer, resultatc
end

#même fonctionnement que passLine en inversé
function dontpass(craps::CrapsGame, gamer:: AbstractGamer)  #pari don't pass
a=rand(craps)
res="null"
    if(a==7) || (a==11)
    #perds la mise
    gamer.capital=gamer.capital-gamer.bet
    gain=-gamer.bet
    res="perdu"
elseif (a==2)|| (a==3)
    #gagne ce que tu as mise
    gamer.capital=gamer.capital + gamer.bet
    gain=gamer.bet
    res="gagné"
elseif(a==12)
    #reprends la mise
    res="fin de manche"
else
    #joue sur le point
   #ResultatCraps.sumd=a

   point=a
    b =rand(craps)
    while (b!=7) & (b!=point)
       b=rand(craps)
        end 
        if(b==point)
        #perds la mise
        gamer.capital=gamer.capital-gamer.bet
        gain=-gamer.bet
        res="perdu"
        elseif (b==7)
          #gagne la mise 
        gamer.capital=gamer.capital+gamer.bet
        gain=gamer.bet
        res="gagné"
        else 
        #relance le de
        end
   
    #sumd=a
end
resultatc=ResultatCraps(gain, a, res)
return gamer, resultatc
end

#pari proposition (chiffre precis) sur un lancer
function prop(x, gamer:: AbstractGamer)  
res="null"
s=readline()  
print("lancer= ",x)
if(x==s)
  #gagne ta mise 
  gamer.capital=gamer.capital+gamer.bet*30
  gain=gamer.bet*30
  res="gagné"
else
    gamer.capital=gamer.capital-gamer.bet
    gain=-gamer.bet
    res="perdu"
end
resultatc=ResultatCraps(gain, x, res)
return gamer, resultatc
end

#comme passline mais a placer n'importe quand
function come(craps::CrapsGame, gamer:: AbstractGamer) 
a=rand(craps)
res="null"
if(a==7) || (a==11)
    #ResultatCraps.sumd=a
    gamer.capital=gamer.capital+gamer.bet
    gain=gamer.bet
    res="gagné"
elseif (a==2)|| (a==3)||(a==12)
    #preds la mise
    gamer.capital=gamer.capital-gamer.bet
     gain=-gamer.bet
    res="perdu"
else
    #jeu sur le point
    b=rand(craps)
    while (b!=7) & (b!=a)
       b=rand(craps)
    end
        if(b==a)
        #gagne ta mise
        gamer.capital=gamer.capital+gamer.bet
        gain=gamer.bet
        res="gagné"
        elseif (b==7)
        #perdu
        gamer.capital=gamer.capital-gamer.bet
         gain=-gamer.bet
        res="perdu"
        else 
        #relance
        end
   #ResultatCraps.sumd
end
resultatc=ResultatCraps(gain, a, res)
return gamer, resultatc
end

#comme dontpass mais a placer n'import quand
#a modifier pour gérer le come out roll personalisé (pareil pour come bet)
function dontcome(craps::CrapsGame, gamer:: AbstractGamer)
a=rand(craps)
res="null"
if(a==7) || (a==11)
    #ResultatCraps.sumd=a
    #perdu
    gamer.capital=gamer.capital-gamer.bet
    gain=-gamer.bet
    res="perdu"
elseif (a==2)|| (a==3)
    #gagne ta mise
    gamer.capital=gamer.capital+gamer.bet
    gain=gamer.bet
    res="gagné"
elseif(a==12)
    #reprends ta mise
    res="neutre"
else
   #ResultatCraps.sumd=a
    b=rand(craps)
    while (b!=7) & (b!=a)
       b=rand(craps)
    end 
        if(b==a)
       #perdu au point
        gamer.capital=gamer.capital-gamer.bet
        gain=-gamer.bet
        res="perdu"
        elseif (b==7)
        #gagne ta mise
        gamer.capital=gamer.capital+gamer.bet
        gain=gamer.bet
        res="gagné"
        end
end
resultatc=ResultatCraps(gain, a, res)
return gamer, resultatc
end