# Mes Recettes — Projet final SwiftUI

Application iOS en français : liste de six recettes, recherche en temps réel, navigation vers les détails et favoris synchronisés. Les images des recettes sont intégrées au catalogue local.

## Ouvrir et exécuter
1. Décompresser cette archive sur un Mac équipé de Xcode 14 ou plus récent et d'un simulateur iOS 16 ou plus récent.
2. Double-cliquer sur `MesRecettes.xcodeproj`.
3. Choisir le scheme **MesRecettes** et un simulateur iPhone récent.
4. Appuyer sur **⌘R** pour construire et exécuter l'application.
5. Si aucune destination iOS n'est installée, installer un runtime dans Xcode > Settings > Platforms/Components.

## Soumission Coursera

| Question | Élément |
|---|---|
| 1 | Capture de la liste initiale : titre, recherche, recettes, vignettes et cœurs |
| 2 | Rechercher « pesto » et capturer uniquement le résultat correspondant |
| 3 | Sélectionner Pâtes au pesto et capturer sa fiche (statut Non favorite) |
| 4 | Toucher Ajouter aux favoris et capturer la fiche mise à jour |
| 5 | Copier le contenu entier de `MesRecettes/ContentView.swift` |
| 6 | Copier le contenu entier de `MesRecettes/RecipeRowView.swift` |
| 7 | Copier le contenu entier de `MesRecettes/RecipeDetailView.swift` |

Dans le simulateur, **⌘S** enregistre une capture. Utiliser par exemple les noms 01-RecipeList.png, 02-Search.png, 03-RecipeDetail.png et 04-FavoriteToggle.png.

## Test d'interface (facultatif)
Le projet inclut `MesRecettesUITests` avec un scénario qui lance l'application, vérifie la liste, effectue une recherche, navigue dans le détail, bascule le favori puis vérifie son état dans la liste. Il demande au simulateur de joindre quatre véritables captures aux résultats du test. Dans Xcode, choisir un simulateur iPhone, appuyer sur **⌘U**, puis ouvrir le Report Navigator (⌘9) et le rapport du test pour retrouver les quatre pièces jointes. En cas d'échec de l'automatisation selon la version du simulateur, les quatre captures peuvent être réalisées manuellement suivant le tableau.

Les favoris restent synchronisés pendant la session de l'application mais ne sont pas persistés après sa fermeture : le devoir demande une gestion via `@State`.

**Vérification** : ce projet a été assemblé dans un environnement Linux. L'exécution et le test Xcode n'y ont pas été possibles ; il faut les effectuer dans le simulateur iOS sur Mac avant la soumission. Aucune capture simulée ou fabriquée n'est fournie.

Les six photos d'illustration ont été générées pour ce projet et sont incluses localement ; aucune connexion Internet n'est nécessaire à l'exécution.

## Générer automatiquement les quatre PNG (Mac, Xcode 16+)

Double-cliquer sur **GenererCaptures.command** ou ouvrir Terminal dans ce
dossier et exécuter :

    bash ./GenererCaptures.command

Le script sélectionne un simulateur iPhone disponible, exécute le test
d'interface, puis exporte les véritables pièces jointes XCTest dans
`Captures-Xcode/<date>/PNG/`. Il ne crée aucun visuel fictif.
Si un test échoue, le rapport Xcode et le journal de compilation permettent de
diagnostiquer l'erreur ; seules les captures réellement obtenues sont exportées.
Le script a été vérifié syntaxiquement sous Linux, mais son exécution Xcode
reste à valider sur un Mac.

## Captures via GitHub Actions (sans Xcode sur le Mac personnel)

Le workflow manuel **Captures réelles du simulateur iOS** s'exécute sur
un runner standard macOS et utilise Xcode/XCTest, pas une reproduction HTML.
Il lance le scénario dans un véritable simulateur iPhone, conserve les
captures XCTest et les exporte en quatre PNG. Après l'exécution, télécharger
l'artefact `MesRecettes-captures-Xcode` depuis l'onglet Actions.
Le journal est également disponible en cas d'échec.
