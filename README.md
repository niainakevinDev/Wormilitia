# Wormilitia — Godot 4 (Android, multijoueur Wi-Fi local)

Mélange de **Worms** (terrain destructible, corde ninja, armes folles) et de **Mini Militia**
(jetpack, double stick tactile, tir en visant). Tout est généré par code : aucun asset à importer.

## Ouvrir / tester
1. Godot 4.x → *Import* → sélectionnez `project.godot`.
2. Lancez (F5). Sur PC : **WASD/flèches** déplacement, **W/Espace** saut + jetpack, **souris** viser/tirer,
   **Q/molette** changer d'arme, **1-4** choisir, **R** recharger, **E** corde ninja, **G** bombe, **Tab** scores, **Échap** menu.
3. Menu **Entraînement (bots)** pour tester seul.

## Contrôles tactiles (Android)
- Stick gauche : bouger ; **pousser vers le haut** = saut puis **jetpack** (maintenu).
  Avec la corde accrochée : haut = raccourcir, bas = rallonger.
- Stick droit : viser ; **pousser à fond = tirer**.
- Boutons : Bombe, Arme (suivante), Rech., Corde, Menu. Touchez aussi les icônes d'armes en haut à droite.

## Multijoueur Wi-Fi / hotspot
- Un téléphone **héberge** ; les autres sont sur le **même Wi-Fi** ou sur le **partage de connexion** de l'hôte.
- Les parties apparaissent automatiquement dans *Rejoindre*. Sinon saisissez l'IP affichée chez l'hôte.
- Ports : UDP **45677** (jeu) et **45678** (découverte). Jusqu'à 8 joueurs + bots (ajoutés par l'hôte).
- Pas de rejoindre en cours de partie.

## Exporter l'APK
1. Godot : *Éditeur > Gérer les modèles d'exportation* → installer les templates de votre version.
2. Installer **JDK 17** et **Android SDK** (command-line tools, platform-tools, build-tools 34, platform 34, CMake/NDK si demandé).
3. *Éditeur > Paramètres de l'éditeur > Export > Android* : renseigner chemins du SDK et du JDK,
   et le **debug keystore**. Pour en créer un :
   `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999`
4. *Projet > Exporter…* → preset **Android** (déjà configuré : arm64, permissions réseau) → **Exporter le projet** (APK).
   Si le preset n'apparaît pas, ajoutez-le (*Ajouter… > Android*) et cochez les permissions
   **Internet**, **Access Network State**, **Access Wifi State**.

## Contenu
- 9 cartes fixes, toutes différentes : Collines (relief, pont, tunnel dans la colline), Montagne de glace (tunnel traversant et puits), Cavernes (réseau de salles), Désert (mesas, arche, pyramide), Base militaire (complexe à étages), Lune (cratères et base sous dôme), Temple de la jungle (pyramide à salles, arbres géants), Forteresse (tours creuses, remparts, donjon), Volcan (cône avec cratère, lave mortelle).
- Plus de 35 armes : pistolet, magnum, uzi, MP5, AK-47, M4, mitrailleuse lourde, minigun, fusils à pompe (pompe, SPAS, double canon), précision et sniper, arbalète, shurikens, bazooka, RPG, missile guidé, salve de roquettes, mortier, mini-nuke, lance-grenades, grenades (classique, fragmentation, banane, sainte), dynamite, mine, lance-flammes, laser, arc électrique, railgun, plasma, mouton explosif, frappe aérienne, téléporteur, batte, katana, marteau.
- 5 types de grenades via les boutons Bombe / Type : classique, collante, Molotov, bombe à clous, impact.
- 20 skins (menu *Personnaliser*), caisses parachutées (armes / soins / munitions), bots.

## Note
Le code n'a pas pu être exécuté lors de sa génération : attendez-vous à corriger quelques erreurs
au premier lancement (la console Godot indique le fichier/ligne).

## Nouveautés (version "pro")
- **3 modes** : Match à mort, Équipes (rouge/bleu, tirs amis désactivés), Course aux armes (chaque frag = arme suivante, 20 niveaux).
- **Minimap**, compte à rebours, annonces (premier sang, multi-éliminations, séries), marqueur de touche, indicateur de direction des dégâts, vignette de santé faible, flash des grosses explosions, caméra de victime (suit le tueur) et vue lointaine au sniper / DMR / railgun.
- **Blindage** (caisse bleue), caisses d'armes / soins / munitions.
- **Décors** posés sur les surfaces (herbe, arbres, torches, tonneaux, cristaux...), éclairage additif (tirs, explosions, torches), traces de brûlure et de sang persistantes, membres qui rebondissent à la mort, poussière, traînées de jetpack, douilles.
- **Bots** à 3 niveaux, qui ramassent les caisses quand ils sont blessés.
- **Musique générée par code** (menu / combat), activable dans le menu.

- Propulseurs dans les **bottes** (plus de jetpack dorsal), style plus adulte : palette sobre, soldats aux proportions réalistes, étalonnage de l'image (désaturation + contraste).
