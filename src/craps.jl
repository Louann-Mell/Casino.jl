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

function point( craps::CrapsGame, gamer::AbstractGamer, point::Int)
    b=rand(craps)
    while (b!=7) && (b!=point)
        b=rand(craps)
    end
    if(b=point) 
        return (gamer.bet, "gagné au point")
    else
        return (gamer.bet, "perdu au point")
    end
end

#voir comment le res est traté (si on aditionne les gains des pass line et des come...)
function come(craps::CrapsGame, gamer:: AbstractGamer) 
    #1er lancer du come bet
comepoint=0
passdone=false
comedone=false
b=rand(craps)
res="null"
    if(b==7) || (b==11)
        #gamer.capital=gamer.capital+gamer.bet
        gain=gamer.bet
        res="gagné sur come bet"
        comedone=true

        elseif (a==2)|| (a==3)||(a==12)
        #preds la mise
        #gamer.capital=gamer.capital-gamer.bet
        gain = -gamer.bet
        res="perdu sur come bet"
        comedone=true
    else
        #jeu sur le point
        comepoint=b
    end
    if (b==point)
        gain= gamer.bet
        res="gagné au pass line"
        passdone=true
    elseif (b==7)
        gain= -gamer.bet
        res="perdu au pass line"
        passdone=true
    end

    while !(passdone &&comedone)
       b=rand(craps)
       if (!passdone)
            if(b==point)
                gain =gamer.bet
                res="pass line gagné au point"
                passdone=true
            elseif(b==7)
                gain= -gamer.bet
                res="pass line perdu au point"
                passdone=true
            end
        if(!comepass)
            if(b==comepoint)
                gain= gamer.bet
                res="gagné au point sur come bet"
                comedone=true
            elseif(b==7)
                gain= -gamer.bet
                res="perdu au point sur come bet"
                comedone=true
            end
        end
    end
    return gain, res
end
end


#a prends le 1er lancer de des
#b prends tous les lancers sur le point
#pari le plus general du craps (facile de gagner)
function passline(craps::CrapsGame, gamer:: AbstractGamer,opt::Int)
a=rand(craps)
res="null"
gain=0
if(a==7) || (a==11)
    #gamer.capital = gamer.capital + gamer.bet #puisqu'on a pas enlevé la mise avant
    gain=gamer.bet
    res="gagné"
elseif (a==2)|| (a==3)||(a==12)
    #gamer.capital= gamer.capital - gamer.bet
    gain= -gamer.bet
    res="perdu"
else
    #jeu sur le point

    res="neutre"  
    point = a
    if(opt==1)
        gain, res = come(craps, gamer, point)
    elseif (opt==2) 
        gain ,res = dontcome(craps, gamer, point)
    else 
        gain, res = point(craps, gamer, point)
    end
    end
    gamer.capital += gain
    return gamer, gain,a, res
end

#A REFAIRE COMME PASS LINE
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