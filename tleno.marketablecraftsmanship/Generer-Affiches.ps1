param([string]$File)
# Builds the French rule lists of Marketable Craftsmanship posters (Utility + ArtPoster description).
$P = 'TlenoArt_Fr_'
function Cap([string]$s) { if ($s.Length -eq 0) { return $s }; $s.Substring(0,1).ToUpper() + $s.Substring(1) }
$ut = New-Object System.Collections.Generic.List[string]
function AddR([string]$sym, [string]$val, [string]$p = '') { $script:ut.Add("$sym$(if($p){"(p=$p)"})->$val") }

# Nouns: word | gender | plural | vowel (elision)
$tw = @'
Amour|m|Amours|y
Mort|f|Morts|n
Éclat|m|Éclats|y
Ère|f|Ères|y
Étoile|f|Étoiles|y
Péché|m|Péchés|n
Destin|m|Destins|n
Mer|f|Mers|n
Royaume|m|Royaumes|n
Clan|m|Clans|n
Dieu|m|Dieux|n
Vaisseau|m|Vaisseaux|n
Romantique|m|Romantiques|n
Don|m|Dons|n
Seigneur|m|Seigneurs|n
Sphère|f|Sphères|n
Arbre|m|Arbres|y
Lune|f|Lunes|n
Machine|f|Machines|n
Jour|m|Jours|n
Ordre|m|Ordres|y
Code|m|Codes|n
Secret|m|Secrets|n
Nuit|f|Nuits|n
Guerre|f|Guerres|n
Rouge|m|Rouges|n
Bleu|m|Bleus|n
Ombre|f|Ombres|y
Fantôme|m|Fantômes|n
Fil|m|Fils|n
Bénédiction|f|Bénédictions|n
Fleur|f|Fleurs|n
Jardin|m|Jardins|n
Zombie|m|Zombies|n
Bête|f|Bêtes|n
Chance|f|Chances|n
Symbole|m|Symboles|n
Sentier|m|Sentiers|n
Route|f|Routes|n
Voyage|m|Voyages|n
Étranger|m|Étrangers|y
Jeu|m|Jeux|n
Arme|f|Armes|y
Dragon|m|Dragons|n
'@
$roles = @'
Cowboy|m|Cowboys|n
Rockstar|f|Rockstars|n
Guerrier|m|Guerriers|n
Commando|m|Commandos|n
Colon|m|Colons|n
Détective|m|Détectives|n
DJ|m|DJ|n
Superstar|f|Superstars|n
Survivant|m|Survivants|n
Idole|f|Idoles|y
Capitaine|m|Capitaines|n
Maître|m|Maîtres|n
Champion|m|Champions|n
As|m|As|y
Astronaute|m|Astronautes|y
Explorateur|m|Explorateurs|y
Docteur|m|Docteurs|n
Pompier|m|Pompiers|n
Compositeur|m|Compositeurs|n
Inventeur|m|Inventeurs|y
Rebelle|m|Rebelles|n
Pape|m|Papes|n
Troubadour|m|Troubadours|n
Oracle|m|Oracles|y
Prophète|m|Prophètes|n
Danseur|m|Danseurs|n
Sorcier|m|Sorciers|n
Chevalier|m|Chevaliers|n
'@
$stories = @'
Histoire|f|Histoires|y
Chronique|f|Chroniques|n
Légende|f|Légendes|n
Mythe|m|Mythes|n
Journal|m|Journaux|n
Récit|m|Récits|n
Conte|m|Contes|n
Tragédie|f|Tragédies|n
Prophétie|f|Prophéties|n
Ballade|f|Ballades|n
Saga|f|Sagas|n
Souvenir|m|Souvenirs|n
'@
function Nouns([string]$tab, [string]$k) {
  foreach ($l in ($tab -split "`r?`n" | Where-Object { $_ })) {
    $w, $g, $pl, $v = $l -split '\|'
    $le = if ($v -eq 'y') { "l'$w" } elseif ($g -eq 'f') { "la $w" } else { "le $w" }
    $du = if ($v -eq 'y') { "de l'$w" } elseif ($g -eq 'f') { "de la $w" } else { "du $w" }
    $mon = if ($g -eq 'f' -and $v -ne 'y') { "Ma $w" } else { "Mon $w" }
    $un = if ($g -eq 'f') { "une $w" } else { "un $w" }
    AddR "$P${k}" $w; AddR "$P${k}s" $pl
    AddR "$P${k}_LeCap" (Cap $le); AddR "$P${k}_le" $le
    AddR "$P${k}_LesCap" "Les $pl"; AddR "$P${k}_les" "les $pl"
    AddR "$P${k}_du" $du; AddR "$P${k}_des" "des $pl"
    AddR "$P${k}_Mon" $mon; AddR "$P${k}_un" $un
  }
}
Nouns $tw 'TW'; Nouns $roles 'R'; Nouns $stories 'S'

# Gender-neutral adjectives (épicènes) : sg | pl
$aa = @'
énigmatique|énigmatiques
fidèle|fidèles
théorique|théoriques
parallèle|parallèles
solidaire|solidaires
antique|antiques
automatique|automatiques
pauvre|pauvres
sensible|sensibles
mince|minces
sphérique|sphériques
fugace|fugaces
paisible|paisibles
solitaire|solitaires
brave|braves
moderne|modernes
sacrilège|sacrilèges
barbare|barbares
solide|solides
spartiate|spartiates
bionique|bioniques
chimique|chimiques
transitoire|transitoires
macho|machos
'@
# Invariable complements, used like adjectives
$ac = @'
de l'ombre
en orbite
sans fin
sans âge
de vif-argent
à nu
d'antan
monstre
de haute naissance
de chair
de métal
hors-la-loi
'@
foreach ($l in ($aa -split "`r?`n" | Where-Object { $_ })) { $s, $p2 = $l -split '\|'; AddR "${P}AA" $s; AddR "${P}AAs" $p2; AddR "${P}AA_Cap" (Cap $s); AddR "${P}A" $s; AddR "${P}As" $p2 }
foreach ($l in ($ac -split "`r?`n" | Where-Object { $_ })) { AddR "${P}A" $l; AddR "${P}As" $l }
# Substantivised adjectives (plural group names), and epithets after a name
foreach ($g in 'Éternels','Énigmatiques','Fidèles','Immortels','Anciens','Barbares','Spartiates','Bioniques','Hors-la-loi','Solitaires','Monstres','Criminels','Infinis','Orbitaux','Machos','Humains','Paisibles','Nouveaux','Braves','Pauvres') { AddR "${P}G" $g }
foreach ($e in "le Fidèle","l'Énigmatique","le Barbare","l'Immortel","le Spartiate","le Bionique","l'Ancien","le Solitaire","le Brave","le Pauvre","le Monstre","l'Infini","le Hors-la-loi","l'Éternel","le Nouveau") { AddR "${P}Ep" $e }

# Verbs: infinitive | passé composé ; T = can take a direct object
$verbs = @'
échouer|a échoué|
périr|a péri|
triompher|a triomphé|
tuer|a tué|T
jouer|a joué|T
l'emporter|l'a emporté|
jouer la comédie|a joué la comédie|
cultiver|a cultivé|T
menacer|a menacé|T
changer|a changé|T
voyager|a voyagé|
tenir bon|a tenu bon|
commander|a commandé|T
réussir|a réussi|
parler|a parlé|
inventer|a inventé|T
vouloir|a voulu|T
aider|a aidé|T
appeler|a appelé|T
finir|a fini|T
chérir|a chéri|T
ne pas oublier|n'a pas oublié|T
visiter|a visité|T
blesser|a blessé|T
apprendre|a appris|T
sauver|a sauvé|T
'@
foreach ($l in ($verbs -split "`r?`n" | Where-Object { $_ })) {
  $inf, $pc, $t = $l -split '\|'
  AddR "${P}v" $inf; AddR "${P}VCap" (Cap $inf); AddR "${P}V_pc" $pc
  if ($t -eq 'T') { AddR "${P}vt" $inf; AddR "${P}VTCap" (Cap $inf); AddR "${P}VT_pc" $pc }
}
AddR "${P}v" 'péter' '0.2'; AddR "${P}VCap" 'Péter' '0.2'; AddR "${P}V_pc" 'a pété' '0.2'
AddR "${P}v" 'craindre' '0.2'; AddR "${P}VCap" 'Craindre' '0.2'; AddR "${P}V_pc" 'a craint' '0.2'
foreach ($a in 'Ratés','Tueurs','Joueurs','Vainqueurs','Fermiers','Voyageurs','Inventeurs','Bavards','Commandants','Visiteurs','Apprentis','Comédiens','Survivants','Sauveurs','Péteurs') { AddR "${P}Ag" $a }

# Kept names
AddR 'TlenoArt_Ut_CoolName' '[NameAnimalMale]'; AddR 'TlenoArt_Ut_CoolName' '[NameAnimalFemale]'
AddR 'TlenoArt_Ut_GoofyName' '[NameAnimalUnisex]'
AddR 'TlenoArt_Ut_Surname' '[ImperialNameLast]'; AddR 'TlenoArt_Ut_Surname' '[NameAnimalUnisex]'

# Suffixes and subtitles
AddR 'TlenoArt_Ut_MediaSuffix' ' [Letter]' '5'; AddR 'TlenoArt_Ut_MediaSuffix' ' [Letter]X'
foreach ($n in '54','20','30','40','50') { AddR 'TlenoArt_Ut_MediaSuffix' " $n[Digit][Digit]" '0.2' }
foreach ($s in ' : Réalité',' : le Jugement',' : Révélations',' : l''Ascension',' : Révolution',' : la Quête',' : le Monde',' : le Tueur','-Man','-land',' : l''Aube',' : la Doctrine',' : l''Odyssée',' : les Survivants',' : les Guerres',' : le Conflit',' : la Compagnie',' : la Rédemption',' : la Chute','-vers',' : la Conspiration',' : la Planète','-mancie') { AddR 'TlenoArt_Ut_MediaSuffix' $s }
AddR 'TlenoArt_Ut_MediaSubtitle' '' '25'; AddR 'TlenoArt_Ut_MediaSubtitle' ' [Number]' '5'; AddR 'TlenoArt_Ut_MediaSubtitle' ' [RomanNumeral]' '5'
foreach ($s in ' : chapitre [Number]',' : volume [Number]',' : épisode [Number]',' : partie [Number]',' : chapitre [RomanNumeral]',' : volume [RomanNumeral]',' : épisode [RomanNumeral]',' : partie [Number]',' : les Origines',' : la Revanche',' : une nouvelle aube',' : seconde chance',' : la Nouvelle Trilogie',' : la Trilogie originale',' : version du réalisateur',' : montage final') { AddR 'TlenoArt_Ut_MediaSubtitle' $s }
AddR 'TlenoArt_Ut_MediaSubtitle' ' 2 : le Retour des mécanoïdes' '0.1'; AddR 'TlenoArt_Ut_MediaSubtitle' ' [Number] : Randy contre-attaque' '0.1'

# Products (invented brand syllables kept)
foreach ($s in 'Meta','Giga','Archo','Ludeo','Rima','Lito','Regal','Mili','Ultra') { AddR 'TlenoArt_Ut_ProductPrefix' $s }
AddR 'TlenoArt_Ut_ProductPrefix' 'Tynan' '0.25'
foreach ($s in 'Monarch','Metro') { AddR 'TlenoArt_Ut_ProductPrefix' $s }
AddR 'TlenoArt_Ut_ProductPrefix' 'Potocki' '0.25'
foreach ($s in 'Crito','Deca','Mol','Urbo','Tekno','Cyber','Nuevo','Neo','Arasa','Terra','Yang','Tele','Futura','Hyper','Sal') { AddR 'TlenoArt_Ut_ProductPrefix' $s }
foreach ($s in 'tex','tron','-Max','trex','dine','Corp','Tech','gen','nics','ne','ma','mo','lodon','Ark','wo','trak','no','lendo','ony','-Tek') { AddR 'TlenoArt_Ut_ProductSuffix' $s }
$bn = @('X-[Number]|','XLR|','[Digit]000|9','[Digit]|9','Série Pro|','One|','Ultimatum|','[RomanNumeral]|','Puissance Thrumbo|','[ImperialNameLast]|','Super|','Type [Digit][Digit]|9','Oméga|','[Digit]0[Digit]0|9','[Digit][Digit]|9','[Letter]|20','[Letter][Digit]|9','[Digit]000[Letter]|9','[Digit][Digit][Letter]|9')
foreach ($b in $bn) { $v, $w = $b -split '\|'; AddR 'TlenoArt_Ut_ProductBrandNumber' $v $w }
foreach ($s in 'une voiture de sport','une moto','un ordinateur','une navette','une console de jeux','un casque de réalité virtuelle','un communicateur','une arme à feu compatible smartlink','un grille-pain','un véhicule tout-terrain','un bras cybernétique','un œil cybernétique','un robot industriel','une armure assistée','un camion','un bulldozer','un composant informatique puissant') { AddR 'TlenoArt_Ut_ProductType' $s }
AddR 'TlenoArt_Ut_ProductType' 'une baguette spéciale pour les câlins en solitaire' '0.08'

# ---- ArtPoster description ----
$ap = New-Object System.Collections.Generic.List[string]
function AddT([string]$val, [string]$p = '') { $script:ap.Add("TlenoArt_ArtPoster_MediaTitle$(if($p){"(p=$p)"})->$val") }
$ap.Add('r_art_name->[physical_description_root]')
$ap.Add('physical_description_root(p=5)->[TlenoArt_ArtPoster_MediaDepiction]')
$ap.Add('physical_description_root->[TlenoArt_ArtPoster_ProductDepiction]')
$ap.Add('TlenoArt_ArtPoster_MediaWriteup->« [TlenoArt_ArtPoster_MediaTitle][TlenoArt_Ut_MediaSubtitle] »[TlenoArt_ArtPoster_MediaDesc]')
$ap.Add('TlenoArt_ArtPoster_ProductWriteup->[TlenoArt_Ut_ProductPrefix][TlenoArt_Ut_ProductSuffix] [TlenoArt_Ut_ProductBrandNumber], [TlenoArt_Ut_ProductType].')
foreach ($s in 'Cette affiche fait la promotion de [TlenoArt_ArtPoster_MediaWriteup].','Cette affiche fait la publicité de [TlenoArt_ArtPoster_MediaWriteup].','Cette affiche montre une création de fan inspirée de [TlenoArt_ArtPoster_MediaWriteup].','Cette affiche rend hommage à [TlenoArt_ArtPoster_MediaWriteup].','Cette affiche célèbre l''héritage de [TlenoArt_ArtPoster_MediaWriteup].') { $ap.Add("TlenoArt_ArtPoster_MediaDepiction->$s") }
foreach ($s in 'Cette affiche fait la promotion du modèle [TlenoArt_ArtPoster_ProductWriteup]','Cette affiche fait la publicité du modèle [TlenoArt_ArtPoster_ProductWriteup]','Cette affiche invite à acheter le modèle [TlenoArt_ArtPoster_ProductWriteup]') { $ap.Add("TlenoArt_ArtPoster_ProductDepiction->$s") }
# Genres are all masculine and start with a vowel or not: only "un" works for all ("le album" otherwise).
# The reputation is part of the genre entries that have no author name, so it never follows a name.
foreach ($s in ', qui est un [TlenoArt_ArtPoster_MediaGenre]',', un [TlenoArt_ArtPoster_MediaGenre]') { $ap.Add("TlenoArt_ArtPoster_MediaDesc->$s") }
$cn = '[TlenoArt_Ut_CoolName]'; $gn = '[TlenoArt_Ut_GoofyName]'; $sn = '[TlenoArt_Ut_Surname]'; $sx = '[TlenoArt_Ut_MediaSuffix]'
function Sym([string]$k) { "[$P$k]" }
AddT "$(Sym TW_LeCap) et $(Sym TW_le)" 3; AddT "$(Sym TW_LeCap) $(Sym TW_du)" 3; AddT "$(Sym TW_LeCap) $(Sym TW_des)" 3; AddT "$(Sym TW_LesCap) et $(Sym TW_le)" 3; AddT "$(Sym TW_LeCap) et $(Sym TW_les)" 3; AddT "$(Sym TW_LeCap) dans $(Sym TW_le)" 2
AddT "$(Sym R_LeCap) et $(Sym TW_les)" 3; AddT "$(Sym R_LeCap) $(Sym TW_des)" 3
AddT "Les $(Sym G)"; AddT (Sym TW_LeCap); AddT (Sym TW_LesCap); AddT (Sym R_LesCap); AddT (Sym R_LeCap); AddT (Sym R_Mon)
AddT "$(Sym TW_LeCap) $(Sym A)" 3; AddT "$(Sym TW_LesCap) $(Sym As)" 3; AddT "$(Sym R_LeCap) $(Sym A)" 3; AddT "$(Sym R_LesCap) $(Sym As)" 3; AddT "Les $(Sym G) $(Sym As)" 3
AddT "$(Sym R_LesCap) et $(Sym TW_le)" 3; AddT "$cn et $(Sym TW_le)" 3
AddT "$cn $(Sym Ep)"; AddT "$gn $(Sym R_le) $(Sym A)"; AddT "$gn $sn $(Sym R_le) $(Sym A)"; AddT "$cn et $sn"; AddT "$gn et ses amis"; AddT "$gn et la bande"; AddT "$cn $gn et la bande"
AddT "Qui est $cn ?"; AddT "Le Secret $(Sym TW_du) $(Sym A)"; AddT "Comment $gn a rejoint $(Sym R_les)"; AddT "$(Sym R_LesCap) et les $(Sym G)"; AddT "$cn $gn et $(Sym TW_le) $(Sym A)"
AddT "$(Sym TW_Mon) $(Sym A)" 3; AddT "$gn $(Sym Ep)"; AddT "Ni $(Sym AA) ni $(Sym AA)"; AddT "Les $(Sym G) et les $(Sym G)"
AddT "$(Sym S_LeCap) de $cn $(Sym Ep)"; AddT "$(Sym S_LeCap) de $cn $sn"; AddT "$(Sym S_LeCap) $(Sym R_des)"; AddT "$(Sym S_LeCap) $(Sym TW_des)"; AddT "$(Sym S_Mon) sur $(Sym TW_les)"
AddT "Pourquoi $(Sym TW_les) sont $(Sym AAs)"; AddT "$(Sym AA_Cap) mais $(Sym AA)"; AddT "$gn est $(Sym A)" 3; AddT "$(Sym S_LeCap) $(Sym A)"; AddT "$(Sym S_LeCap) $(Sym R_du)"; AddT "$(Sym R_LeCap) est $(Sym A)"; AddT "$gn et $(Sym S_le) $(Sym R_du)"
AddT "$(Sym R_LeCap) et $(Sym R_le)" 3; AddT "$(Sym R_LesCap) contre $(Sym R_les)"; AddT "Les $(Sym G) sont $(Sym AAs)"; AddT "$(Sym TW_LeCap) : $(Sym S_le) véritable"; AddT "${cn} : $(Sym S_le) $(Sym A)"
AddT "$gn aime $gn"; AddT "$gn aime $(Sym TW_les)"; AddT "$gn déteste $gn"; AddT "$gn déteste $(Sym R_les)"; AddT "La Puissance de $cn"; AddT "La Puissance $(Sym TW_du)"; AddT "$cn et $(Sym S_le) $(Sym TW_du)"; AddT "Tout sur $cn"
AddT "Le Devoir $(Sym R_du)"; AddT "${sn}, amant $(Sym R_du)"; AddT "$(Sym R_LeCap) du nom de $cn"; AddT "$gn sauve $cn"; AddT "$gn sauve $(Sym TW_le)"; AddT "$(Sym R_LeCap) $(Sym TW_du)"; AddT "Les $(Sym G) et $gn"; AddT "Entre $(Sym TW_le) et $(Sym TW_le)"
AddT "$cn $sn"; AddT "$(Sym TW_LeCap) du nom de $cn"; AddT "Le Xénotype $(Sym TW)"; AddT "L'Arme $(Sym A)"; AddT "$(Sym S_LeCap) $(Sym R_du) $cn"; AddT "Le Monde $(Sym TW_des)"; AddT "L'Univers des $(Sym G)"; AddT "Devenir $(Sym R)"; AddT "Je suis $(Sym S_le)"; AddT "Je suis $cn" 2
AddT "$cn $sn : $(Sym S_le)"; AddT "$(Sym TW_LeCap) par $(Sym TW_le)"; AddT "$(Sym TW_LeCap) sur $(Sym TW_le)"; AddT "$(Sym TW_LeCap) dans $(Sym TW_le) des $(Sym G)"; AddT "$cn $sn $(Sym R_le)"; AddT "$cn $sn et $(Sym TW_le)"; AddT "La Vie de $cn $sn"; AddT "$cn $sn rencontre $(Sym R_les)"; AddT "$(Sym S_LeCap) de $cn $sn"
AddT "$(Sym R_LeCap) qui $(Sym VT_pc) $(Sym TW_le)"; AddT "Comment j'ai rencontré $cn $sn"
AddT "$(Sym R)$sx" 2; AddT "$cn$sx" 2; AddT "$(Sym S)$sx" 2; AddT "$(Sym TW)$sx" 2; AddT "$(Sym G)$sx"; AddT "Les $(Sym G) $(Sym TW_du)$sx" 3; AddT "$(Sym TW_LeCap) $(Sym A)$sx" 3
AddT "Je te demande de $(Sym v)"; AddT "$(Sym VCap), s'il te plaît"; AddT "$(Sym VCap), sinon…"; AddT "$(Sym VCap) ou $(Sym v)"; AddT "Les $(Sym Ag)"; AddT "Comment $cn $(Sym V_pc)"; AddT "Pourquoi $cn $(Sym V_pc)"; AddT "Ce que $cn $(Sym VT_pc)"; AddT "$cn doit $(Sym v) ?"
AddT "$cn $(Sym V_pc)" 3; AddT "$cn va $(Sym v)" 3; AddT "$(Sym VCap) et $(Sym v)" 3; AddT "Les $(Sym Ag) $(Sym TW_du)"; AddT "$(Sym VTCap) $cn"; AddT "$(Sym TW_LeCap) à $(Sym vt)" 3; AddT "$(Sym VTCap) $(Sym R_les)"; AddT "$(Sym VTCap) $(Sym TW_les)" 3
AddT '[Letter][Letter][Letter]'; AddT "[Digit] $(Sym Rs)"; AddT "[Digit] $(Sym TWs)"; AddT '[Letter][Digit]'; AddT '[Letter][Letter][Letter]-[Digit]'; AddT '[Letter][Letter][Letter][Letter]'
AddT "${cn}, $cn et $cn" 3; AddT "$cn est si $(Sym AA)"; AddT "$cn $(Sym V_pc)$sx" 3; AddT "$sn et $(Sym TW_le)$sx" 3; AddT "$(Sym R) $sn$sx" 3; AddT "[Letter][Letter][Letter]$sx" 3; AddT "[Digit] $(Sym Rs)$sx" 3; AddT "[Digit] $(Sym TWs)$sx" 3
AddT "$(Sym TW_LeCap) appartient aux $(Sym Rs)"; AddT "$(Sym TW_LeCap) et $(Sym TW_le)$sx" 3; AddT "$(Sym S_LeCap) de $cn [Letter]. $sn" 3; AddT "Entrez dans $(Sym TW_le)$sx"; AddT "$(Sym S_LeCap) $(Sym TW_du)$sx" 3; AddT "$(Sym S_LeCap) $(Sym R_du) $(Sym A)$sx" 3; AddT "$cn $(Sym A)$sx" 3; AddT "$(Sym TW_Mon) $(Sym A)$sx"
AddT "[Digit] $(Sym TWs) $(Sym As)" 3; AddT "[Digit] $(Sym Rs) $(Sym As)" 3; AddT "Il faut $(Sym vt) $(Sym TW_les)"; AddT "$(Sym VCap) maintenant, $sn"; AddT "$sn était $(Sym TW_un)" 3; AddT "Les $(Sym Ag) et les $(Sym Ag)" 3; AddT "$(Sym R_LeCap) doit $(Sym v)" 3; AddT "$(Sym R_LeCap) va $(Sym vt) $(Sym TW_les)" 3
$genres = @('jeu vidéo|','jeu vidéo de l''immortel Tynan Sylvester|0.01','jeu vidéo du développeur indépendant [TlenoArt_Ut_CoolName] [TlenoArt_Ut_Surname]|','jeu de société|','roman|','film|2','film du réalisateur [TlenoArt_Ut_CoolName] [TlenoArt_Ut_Surname]|2','feuilleton télévisé|2','film sorti directement sur carte de données|','spectacle de théâtre|0.25','album du groupe [TlenoArt_ArtPoster_MediaTitle]|3','album de [TlenoArt_Ut_CoolName] [TlenoArt_Ut_Surname]|','album|2','roman visuel|','divertissement interactif|','feuilleton radiophonique|0.25','jeu en réalité virtuelle|','ouvrage littéraire|','dessin animé|','opéra|0.25')
$genres = $genres -replace 'album du groupe \[TlenoArt_ArtPoster_MediaTitle\]', 'album du groupe “[TlenoArt_ArtPoster_MediaTitle]”'
foreach ($g in $genres) { $v, $w = $g -split '\|'; if ($v -notmatch '\[') { $v += '[TlenoArt_ArtPoster_MediasReputation]' }; $ap.Add("TlenoArt_ArtPoster_MediaGenre$(if($w){"(p=$w)"})->$v") }
$ap.Add('TlenoArt_ArtPoster_MediasReputation(p=25)->')
foreach ($r in 'acclamé par la critique','confidentiel mais raffiné','d''une influence durable','quelque peu controversé','qui a fait un tabac','populaire jusque dans les mondes périphériques','très long mais jamais ennuyeux','célèbre','plutôt obscur','très confidentiel','qui aurait été créé sur un monde périphérique','devenu un classique des mondes avancés','encensé par la critique','éreinté par la critique mais resté dans les cœurs','qui a défini son genre','pénétrant','mièvre','chargé de pathos','subtil et de bon goût') { $ap.Add("TlenoArt_ArtPoster_MediasReputation-> $r") }

function Block([System.Collections.Generic.List[string]]$l) { ($l | ForEach-Object { '    <li>' + ($_ -replace '&','&amp;' -replace '<','&lt;' -replace '>','&gt;') + '</li>' }) -join "`r`n" }
$x = [IO.File]::ReadAllText($File, [Text.Encoding]::UTF8)
foreach ($pair in @(@('TlenoArtUtility_Utility', $ut), @('TlenoArtDescription_ArtPoster', $ap))) {
  $tag = "$($pair[0]).rulePack.rulesStrings"
  $re = "(?s)(<$([regex]::Escape($tag))>)\s*(?:<li>TODO</li>\s*)+(</$([regex]::Escape($tag))>)"
  if ($x -notmatch $re) { throw "Bloc introuvable ou déjà rempli : $tag" }
  $x = [regex]::Replace($x, $re, { param($m) $m.Groups[1].Value + "`r`n" + (Block $pair[1]) + "`r`n  " + $m.Groups[2].Value })
  "$tag : $($pair[1].Count) règles"
}
[IO.File]::WriteAllText($File, $x, (New-Object Text.UTF8Encoding $true))
