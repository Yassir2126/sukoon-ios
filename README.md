<p align="center">
  <img src="docs/images/banner.png" alt="Sukoon — Arrêter la musique, pas à pas" width="100%">
</p>

# Sukoon 🌙

**Sukoon** (« sérénité » en arabe) est une application iOS qui aide les musulmans à arrêter d'écouter de la musique, **progressivement** plutôt que du jour au lendemain.

Le principe tient en trois phrases :

1. Sukoon **bloque tes applis de musique** (Spotify, Apple Music, Amazon Music, YouTube Music…) avec l'API Temps d'écran d'Apple.
2. Pour les débloquer, tu dois **réussir un quiz de 10 questions sur l'Islam** (8 bonnes réponses minimum).
3. Le temps d'écoute que tu gagnes **diminue à chaque niveau**, jusqu'à atteindre zéro au niveau 9.

L'app est écrite en SwiftUI, fonctionne entièrement sur l'appareil (aucun compte, aucun serveur) et existe en français et en anglais.

> **À propos des images.** Les écrans ci-dessous sont des illustrations redessinées à partir du code SwiftUI (mêmes couleurs, mêmes textes, même mise en page), avec des données d'exemple. Ce ne sont pas des captures prises sur un iPhone.

## Sommaire

- [Le cycle d'une journée](#le-cycle-dune-journée)
- [Visite guidée de l'app](#visite-guidée-de-lapp)
  - [1. Premier lancement : un plan personnel](#1-premier-lancement--un-plan-personnel)
  - [2. L'écran d'accueil](#2-lécran-daccueil)
  - [3. Le quiz de déblocage](#3-le-quiz-de-déblocage)
  - [4. Les niveaux et l'XP](#4-les-niveaux-et-lxp)
  - [5. Tenir bon dans les moments difficiles](#5-tenir-bon-dans-les-moments-difficiles)
  - [6. Suivre sa progression](#6-suivre-sa-progression)
  - [7. Widgets, écran verrouillé et Dynamic Island](#7-widgets-écran-verrouillé-et-dynamic-island)
  - [8. Réglages](#8-réglages)
- [Abonnement](#abonnement)
- [Vie privée](#vie-privée)
- [Comment fonctionne le blocage](#comment-fonctionne-le-blocage)
- [Architecture du projet](#architecture-du-projet)
- [Lancer le projet](#lancer-le-projet)
- [Publication sur l'App Store](#publication-sur-lapp-store)
- [Idées pour la suite](#idées-pour-la-suite)

## Le cycle d'une journée

<p align="center">
  <img src="docs/images/flow.png" alt="Bloqué, quiz, session d'écoute, reblocage automatique" width="100%">
</p>

Par défaut, les applis de musique sont bloquées. Un quiz réussi ouvre une session d'écoute limitée au temps qu'il te reste pour la journée. Quand ce temps est consommé, les applis se rebloquent toutes seules, même si Sukoon est fermée. Le lendemain, le compteur repart, et chaque jour passé sans musique te rapproche du niveau suivant, où le temps autorisé est plus court.

## Visite guidée de l'app

### 1. Premier lancement : un plan personnel

<p align="center">
  <img src="docs/images/onboarding.png" alt="Écran de bienvenue, plan personnel et abonnement" width="100%">
</p>

Au premier lancement, Sukoon pose **9 questions** pour construire un plan adapté à tes habitudes réelles :

| Question | À quoi elle sert |
|---|---|
| Ton prénom | Personnaliser l'accueil (« Salam, Yassir ») |
| Combien d'heures par jour tu écoutes | Point de départ de ton temps quotidien |
| À quelle fréquence tu lances de la musique | Profil d'écoute |
| Quand tu écoutes (études, sport, voiture, douche…) | Conseils du jour ciblés sur tes déclencheurs |
| Si tu as déjà essayé d'arrêter | Profil d'écoute |
| Si tu connaissais l'avis de la majorité des savants | Suivi d'un écran « Les preuves » (Coran 31:6, Sahih al-Bukhari 5590) |
| Ta plus grande raison d'arrêter | Rappelée dans ton plan |
| Par quoi tu veux remplacer la musique | Mise en avant dans la bibliothèque |
| Ton rythme : Doux, Équilibré ou Ambitieux | Vitesse à laquelle le temps diminue |

L'app affiche ensuite ton plan, puis demande dans l'ordre : l'accès à **Temps d'écran**, le **choix des applis à bloquer** (via le sélecteur système d'Apple), l'autorisation des **rappels quotidiens**, et enfin l'**abonnement** avec une semaine d'essai gratuit.

### 2. L'écran d'accueil

<p align="center">
  <img src="docs/images/home.png" alt="Écran d'accueil de Sukoon" width="760">
</p>

Tout se pilote depuis l'accueil :

- **Cette semaine** : une pastille par jour. Vert clair pour un jour sans musique, teinte foncée pour un jour où tu as écouté, un cercle pour aujourd'hui. Un appui ouvre le calendrier complet, mois par mois, avec ta série actuelle, ta meilleure série et ton total de jours sans musique.
- **Ta progression** : l'anneau d'XP avec ton niveau, son nom (« Engagé »), ta série de jours sans musique et l'XP qu'il reste avant le niveau suivant.
- **Bloqué / Session** : l'état du blocage. Un appui rouvre le sélecteur pour changer les applis bloquées.
- **Temps restant aujourd'hui** : ce qu'il te reste à écouter pour la journée.
- **Le grand bouton** change selon la situation : lancer le quiz, terminer la session et rebloquer tout de suite, ou un message quand le temps du jour est épuisé ou que le quiz est en pause.
- **Une envie de musique ?** et **Remplace le silence** : les deux outils pour résister (voir [section 5](#5-tenir-bon-dans-les-moments-difficiles)).
- **Conseil du jour** : un conseil pratique, différent chaque jour et adapté à tes déclencheurs. Il s'affiche aussi en plein écran à la première ouverture de la journée.
- **« J'ai écouté en dehors de l'app »** : un bouton discret pour avouer honnêtement un écart. Il marque la journée et remet la série à zéro, sans reproche : l'app répond par un message sur le tawbah et débloque même le badge *As-Sadiq*.

### 3. Le quiz de déblocage

<p align="center">
  <img src="docs/images/quiz.png" alt="Quiz de déblocage et passage de niveau" width="760">
</p>

- **10 questions** tirées au hasard parmi **80** (Coran, sira, piliers, bases du fiqh), avec les réponses mélangées à chaque fois.
- Il faut **8 bonnes réponses sur 10** pour débloquer.
- Chaque réponse affiche une explication « Le savais-tu ? » : on apprend même en se trompant.
- La difficulté suit ton niveau : questions faciles et moyennes aux niveaux 1 à 3, toutes les questions aux niveaux 4 à 6, et plus de questions faciles à partir du niveau 7.
- **Deux échecs d'affilée** déclenchent une pause de **30 minutes** avant de pouvoir réessayer.
- Un quiz réussi rapporte **+10 XP** et démarre une session d'écoute pour le temps qu'il te reste aujourd'hui.

Pendant une session, tu peux à tout moment appuyer sur « Terminer et rebloquer » : c'est ce qui débloque les badges *Maîtrise de Soi* et *Volonté de Fer*.

### 4. Les niveaux et l'XP

<p align="center">
  <img src="docs/images/levels.png" alt="Temps d'écoute quotidien par niveau" width="100%">
</p>

Le temps quotidien est calculé à partir de **tes** habitudes :

```
temps du jour = temps habituel × fraction du niveau × rythme   (arrondi à 5 min)
```

| Niveau | Nom | Fraction du temps habituel |
|---|---|---|
| 1 | Premier Pas | 100 % |
| 2 | Chercheur | 75 % |
| 3 | Engagé | 60 % |
| 4 | Constant | 50 % |
| 5 | Discipliné | 40 % |
| 6 | Résilient | 30 % |
| 7 | Presque Arrivé | 20 % |
| 8 | Dernière Ligne | 10 % |
| 9 | Libéré | 0 % — plus de musique |

Le rythme choisi au départ multiplie le tout : **Doux** × 1,0, **Équilibré** × 0,8, **Ambitieux** × 0,6.

On monte de niveau en gagnant de l'XP (il faut `niveau × 100` XP pour passer au suivant) :

| Action | XP |
|---|---|
| Une journée complète sans musique | +15 |
| Un quiz réussi | +10 |
| Une envie surmontée (exercice de 2 minutes terminé) | +5 |

Ouvrir l'app ne rapporte rien en soi : seuls les jours sans musique, le savoir et la résistance font avancer. Chaque passage de niveau déclenche une animation plein écran qui annonce le nouveau temps quotidien.

### 5. Tenir bon dans les moments difficiles

<p align="center">
  <img src="docs/images/support.png" alt="Exercice de respiration et bibliothèque de remplacements" width="760">
</p>

**Une envie de musique ?** C'est le « bouton panique ». Il lance 2 minutes de respiration guidée (inspire 4 s, retiens 4 s, expire 6 s) accompagnée de dhikr qui changent à chaque cycle : *SubhanAllah, Alhamdulillah, La ilaha illa Allah, Allahu Akbar, Astaghfirullah*… L'exercice s'ouvre sur le verset 13:28, et le terminer rapporte +5 XP.

**Remplace le silence.** Une bibliothèque de liens vers de quoi remplir le vide laissé par la musique : Coran (Quran.com, Quran Central), conférences et podcasts (Muslim Central, Yaqeen Institute), nasheeds sans instruments, livres audio (LibriVox), hadiths (Sunnah.com), ou simplement le dhikr.

**Rappel quotidien.** Chaque soir à 20 h, une notification rappelle ta série, ton niveau et donne un conseil pratique.

### 6. Suivre sa progression

<p align="center">
  <img src="docs/images/progress.png" alt="Statistiques et badges" width="760">
</p>

L'onglet **Stats** résume le parcours : temps de musique utilisé, jours sans musique, série en cours, niveau, questions répondues, précision aux quiz, quiz réussis, sessions d'écoute, limite quotidienne actuelle et date de début.

L'onglet **Badges** contient **29 badges** répartis en cinq familles. Chaque badge débloqué a droit à son animation plein écran.

| Famille | Badges |
|---|---|
| **Parcours** (4) | Bismillah · Première Semaine · Un Mois Complet · Visiteur Fidèle |
| **Savoir** (10) | Étudiant · Chercheur de Savoir · Étudiant Dévoué (10 quiz) · Savant en Devenir (25) · Talib al-Ilm (50) · Sans Faute (10/10) · Esprit Brillant (5 quiz parfaits) · Esprit Curieux (100 questions) · Encyclopédie (500) · Esprit Vif (90 % de précision) |
| **Jours sans musique** (7) | Première Lueur · Étincelle (3 jours d'affilée) · Flamme Constante (7) · Sabr (14) · Istiqamah (30) · Transformé (90) · Collectionneur de Lumière (50 jours au total) |
| **Discipline** (5) | Maîtrise de Soi · Volonté de Fer · Première Victoire · Forteresse · As-Sadiq |
| **Niveaux** (3) | Engagé (niveau 3) · Résilient (niveau 6) · Libéré (niveau 9) |

### 7. Widgets, écran verrouillé et Dynamic Island

- **Widget « Level ring »** : ton niveau et ta progression d'XP (petit format et format circulaire pour l'écran verrouillé).
- **Widget « Clean streak »** : ta série de jours sans musique et ton niveau (petit format, circulaire et rectangulaire).
- **Live Activity** : pendant une session d'écoute, un compte à rebours s'affiche sur l'écran verrouillé et dans la Dynamic Island, avec le moment où les applis se rebloqueront.

### 8. Réglages

L'onglet **Settings** affiche ton profil (prénom, date de début, niveau, rythme, écoute habituelle) et permet de changer les applis bloquées, de réappliquer le blocage, de gérer ou restaurer l'abonnement, de lire la politique de confidentialité, et de **supprimer le compte et toutes les données** d'un seul geste.

## Abonnement

| | Mensuel | Annuel |
|---|---|---|
| Prix | 10,99 $ / mois | 104,99 $ / an (environ 20 % d'économie) |
| Essai gratuit | 1 semaine | 1 semaine |
| Identifiant produit | `sukoon.premium.monthly` | `sukoon.premium.yearly` |

L'abonnement passe par **StoreKit 2** : Apple gère l'essai, la facturation, le renouvellement, l'annulation et le partage familial. Il n'y a aucun serveur à maintenir. Le fichier `Sukoon.storekit` permet de tester le paywall en local sans App Store Connect.

## Vie privée

Tout reste sur l'iPhone : pas de compte, pas de serveur, pas d'analytics, pas de publicité. Sukoon ne peut même pas voir le nom des applis que tu bloques : Apple ne lui transmet que des jetons opaques.

La politique de confidentialité et la page de présentation sont dans le dossier [`docs/`](docs/) de ce dépôt, publié avec GitHub Pages sur <https://yassir2126.github.io/sukoon-ios/> (politique : <https://yassir2126.github.io/sukoon-ios/privacy/>).

## Comment fonctionne le blocage

Apple ne permet pas à une app d'en bloquer une autre directement. La seule méthode autorisée est l'**API Temps d'écran** (`FamilyControls` + `ManagedSettings` + `DeviceActivity`) :

1. L'utilisateur accorde l'autorisation Temps d'écran une fois, pendant l'onboarding.
2. Le sélecteur système `FamilyActivityPicker` s'ouvre, et l'utilisateur choisit ses applis de musique (ou toute la catégorie *Musique*).
3. `ManagedSettingsStore.shield` bloque ces applis : iOS affiche son propre écran de blocage à leur ouverture.
4. Après un quiz réussi, le blocage est levé et une surveillance `DeviceActivity` démarre, avec un seuil d'utilisation égal au temps restant du jour.
5. L'extension **SukoonMonitor** reçoit un point de contrôle toutes les 5 minutes d'écoute réelle (les pauses ne comptent pas) pour mettre à jour le temps restant. Quand le seuil final est atteint, elle remet le blocage, même si l'app principale ne tourne pas.
6. À chaque nouveau jour, le blocage est réappliqué si aucune session n'est en cours.

## Architecture du projet

<p align="center">
  <img src="docs/images/architecture.png" alt="Architecture : app, extension monitor, widgets et stockage partagé" width="100%">
</p>

| Chemin | Rôle |
|---|---|
| `Sukoon/` | L'app SwiftUI : `Views/` (écrans), `Managers/` (logique), `Resources/` (questions, icône) |
| `Sukoon/Managers/BlockingManager.swift` | Autorisation Temps d'écran, blocage, sessions d'écoute |
| `Sukoon/Managers/ProgressStore.swift` | Niveaux, XP, statistiques, badges, célébrations |
| `Sukoon/Managers/QuizManager.swift` | Tirage des 10 questions selon le niveau |
| `Sukoon/Managers/SubscriptionManager.swift` | Abonnement StoreKit 2 |
| `Sukoon/Managers/NotificationManager.swift` | Rappels quotidiens et conseils du jour |
| `Sukoon/Resources/questions.json`, `questions_fr.json` | Les 80 questions, en anglais et en français |
| `SukoonMonitor/` | Extension `DeviceActivityMonitor` : rebloque quand la limite est atteinte |
| `SukoonWidgets/` | Widgets et Live Activity |
| `Shared/` | Modèles et `SharedStore` (App Group) partagés par les trois cibles |
| `Sukoon.storekit` | Configuration StoreKit locale |
| `project.yml` | Spécification XcodeGen qui génère `Sukoon.xcodeproj` |
| `reinstall.sh` | Recompile et réinstalle l'app sur l'iPhone branché |
| `APPSTORE.md` | Kit de soumission App Store (textes, mots-clés, checklist) |

**Langues.** L'app est en anglais et en français. Les textes passent par une fonction `loc("English", "Français")` qui suit la langue de l'iPhone ; les questions ont un fichier par langue.

## Lancer le projet

Prérequis : un Mac avec Xcode, un iPhone sous **iOS 17 ou plus**, et [XcodeGen](https://github.com/yonaskolb/XcodeGen) si tu modifies `project.yml`.

1. Ouvre `Sukoon.xcodeproj` et choisis ton **équipe** dans *Signing & Capabilities* pour les trois cibles.
2. Vérifie que l'**App Group** `group.com.yassir.sukoon` existe sur ton équipe. Si tu changes son nom, mets à jour `SharedStore.appGroupID`.
3. Lance l'app **sur un vrai iPhone**. Le blocage Temps d'écran ne fonctionne pas dans le simulateur.
4. Le schéma utilise déjà `Sukoon.storekit` : le paywall et l'essai gratuit fonctionnent en local.

**Le blocage réel demande un compte Apple Developer payant** (99 $/an), car il repose sur l'entitlement *Family Controls*. Dans `project.yml`, cet entitlement est actuellement commenté pour que l'app compile avec un compte gratuit. Dans ce cas, l'app tourne en **mode test** : tout fonctionne (quiz, niveaux, badges, compte à rebours) sauf le blocage effectif des applis. Pour l'activer :

1. Décommente `com.apple.developer.family-controls` aux deux endroits indiqués dans `project.yml`.
2. Régénère le projet :

```bash
xcodegen generate
```

3. Pour distribuer sur TestFlight ou l'App Store, demande l'entitlement de distribution pour `com.yassir.sukoon` et `com.yassir.sukoon.monitor` sur <https://developer.apple.com/contact/request/family-controls-distribution>.

Avec un compte gratuit, le profil de provisionnement expire au bout de 7 jours. Le script suivant recompile et réinstalle l'app sur l'iPhone branché, en conservant les données :

```bash
./reinstall.sh
```

## Publication sur l'App Store

Tout ce qu'il faut pour App Store Connect est prêt dans [APPSTORE.md](APPSTORE.md) : nom et sous-titre, descriptions en français et en anglais, mots-clés, plan des captures d'écran, configuration des abonnements, réponses au questionnaire de confidentialité, notes pour l'équipe de validation et checklist finale.

## Idées pour la suite

- Synchronisation (CloudKit ou Supabase) pour des comptes, des classements ou un suivi en famille.
- Une banque de questions plus grande.
- Un écran de blocage personnalisé grâce à une extension `ShieldConfiguration`.
- Une version arabe.
