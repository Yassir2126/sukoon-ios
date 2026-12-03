# Sukoon — App Store submission kit

Everything you need to fill in App Store Connect. Copy-paste ready.

---

## 1. App identity

| Field | Value |
|---|---|
| **App name** (30 chars max) | `Sukoon — Quit Music` |
| **Subtitle** (30 chars max) | `Blocker, quiz & daily streaks` |
| **Bundle ID** | `com.yassir.sukoon` |
| **Primary category** | Lifestyle |
| **Secondary category** | Health & Fitness |
| **Age rating** | 4+ (answer "No" to everything in the questionnaire) |
| **Price** | Free (with in-app subscription) |
| **Privacy Policy URL** | `https://yassir2126.github.io/sukoon-ios/privacy/` |

## 2. Promotional text (170 chars, editable anytime without review)

> The gentle way to stop listening to music — block your apps, earn access with Islamic knowledge, and watch your daily limit shrink to zero. Bismillah.

## 3. Description (English)

> **Leaving music behind is hard. Sukoon makes it a journey.**
>
> Sukoon blocks Spotify, Apple Music, Amazon Music, YouTube Music and any music app you choose — and only unlocks them when you earn it, by answering 10 questions about Islam.
>
> **YOUR PLAN, NOT A GENERIC ONE**
> Tell Sukoon how much you listen today, when the urges hit, and how fast you want to quit. Your daily allowance starts near your real habits and shrinks level by level — until it reaches zero, in shaa Allah.
>
> **EARN YOUR LISTENING TIME**
> • Pass a 10-question quiz (80+ questions on Quran, seerah, fiqh basics) to unlock a session
> • Learn something from every answer with built-in explanations
> • Your apps re-lock automatically when the day's time is used
>
> **STAY STRONG**
> • "Feeling the urge?" — a 2-minute guided breathing exercise with dhikr for the hardest moments
> • A library of replacements: Quran recitation, lectures, vocal nasheeds, audiobooks
> • Daily advice, tailored to your triggers
>
> **WATCH YOURSELF CHANGE**
> • Clean-day streaks and a calendar of your journey
> • 29 badges to unlock — from "First Light" to "Istiqamah"
> • Levels, XP, widgets, and Dynamic Island support
> • An honest "I slipped" button — because tawbah is part of the path
>
> **PRIVATE BY DESIGN**
> Everything stays on your iPhone. No accounts, no servers, no analytics, no ads. We literally cannot see your data.
>
> 1 week free, then $10.99/month or $104.99/year. Cancel anytime.

## 4. Description (French — for the France/Canada/Belgium/Morocco storefronts)

> **Arrêter la musique, c'est dur. Sukoon en fait un voyage.**
>
> Sukoon bloque Spotify, Apple Music, Amazon Music, YouTube Music et toutes les applis de musique que tu choisis — et ne les débloque que lorsque tu le mérites, en répondant à 10 questions sur l'Islam.
>
> **TON PLAN, PAS UN PLAN GÉNÉRIQUE**
> Dis à Sukoon combien tu écoutes aujourd'hui, quand les envies frappent, et à quelle vitesse tu veux arrêter. Ton temps quotidien démarre proche de tes habitudes réelles et diminue niveau après niveau — jusqu'à zéro, in shaa Allah.
>
> **MÉRITE TON TEMPS D'ÉCOUTE**
> • Réussis un quiz de 10 questions (80+ questions sur le Coran, la sira, les bases du fiqh)
> • Apprends à chaque réponse grâce aux explications intégrées
> • Tes applis se rebloquent automatiquement quand le temps du jour est épuisé
>
> **TIENS BON**
> • « Une envie de musique ? » — 2 minutes de respiration guidée avec dhikr
> • Une bibliothèque de remplacements : Coran, conférences, nasheeds, livres audio
> • Un conseil quotidien, adapté à tes déclencheurs
>
> **REGARDE-TOI CHANGER**
> • Séries de jours sans musique et calendrier de ton parcours
> • 29 badges à débloquer — de « Première Lueur » à « Istiqamah »
> • Niveaux, XP, widgets et Dynamic Island
> • Un bouton honnête « j'ai écouté » — car le tawbah fait partie du chemin
>
> **PRIVÉ PAR CONCEPTION**
> Tout reste sur ton iPhone. Pas de compte, pas de serveur, pas de tracking, pas de pub.
>
> 1 semaine gratuite, puis 10,99 $/mois ou 104,99 $/an. Annulable à tout moment.

## 5. Keywords (100 chars max, comma-separated, no spaces needed)

EN: `quit music,music blocker,islam,muslim,haram,quran,habit,screen time,dhikr,deen,streak,app blocker`

FR: `arreter musique,bloqueur,islam,musulman,coran,habitude,temps ecran,dhikr,haram,serie,bloquer apps`

## 6. Screenshots plan (6.9" iPhone required; reuse for 6.5")

Take these in the Simulator (⌘S saves to Desktop) with seeded progress:
1. **Home** — week strip, XP ring at level 3+, streak pill ("Your journey at a glance")
2. **Quiz** — a question mid-answer with the explanation card ("Unlock with knowledge")
3. **Level-up celebration** — the burst animation ("Every level shrinks your allowance")
4. **Badges grid** — several unlocked ("29 milestones to earn")
5. **Urge screen** — breathing circle ("For the hardest moments")
6. **Paywall** — plan cards ("1 week free")

Caption overlay style: deep teal background strip, pale lime text, serif font — consistent with the brand.

## 7. Subscriptions (Features → In-App Purchases)

Subscription Group: **Sukoon Premium**

| Field | Monthly | Annual |
|---|---|---|
| Product ID | `sukoon.premium.monthly` | `sukoon.premium.yearly` |
| Reference name | Monthly | Annual |
| Duration | 1 month | 1 year |
| Price | $10.99 | $104.99 |
| Intro offer | 1 week free | 1 week free |
| Family Sharing | On | On |
| Display name | Sukoon Premium Monthly | Sukoon Premium Annual |
| Description | Full access to Sukoon | Full access to Sukoon, billed once a year |

## 8. App Privacy questionnaire

Answer: **"Data is not collected"** — for every category. (True: everything is on-device; StoreKit purchases are Apple's data, not yours.)

## 9. App Review notes (paste into the "Notes" box — this prevents 90% of rejections for this kind of app)

> Sukoon helps Muslim users reduce and stop music listening by choice.
>
> • The app uses the Family Controls / Screen Time API (com.apple.developer.family-controls) so users can voluntarily block their own music apps. The user selects apps themselves via the system FamilyActivityPicker during onboarding. This is a self-control use case, identical in mechanism to focus/habit apps.
> • The DeviceActivity monitor extension re-applies the user's own chosen restrictions when their self-set daily limit is reached.
> • Religious content: the app contains Islamic educational quiz questions and motivational content. It is respectful, educational, and aimed at practicing Muslims who wish to change their own habits.
> • Subscription: 1-week free trial then auto-renewing; paywall shown after onboarding with Privacy Policy and Terms links.
>
> Demo: onboarding → questionnaire → Screen Time permission → app selection → paywall (sandbox). Pass the quiz (8/10) to unlock a timed listening session.

## 10. Pre-submission checklist

- [ ] Paid Apple Developer Program active
- [ ] Family Controls **distribution** entitlement approved for `com.yassir.sukoon` AND `com.yassir.sukoon.monitor` (apply: https://developer.apple.com/contact/request/family-controls-distribution)
- [ ] Uncomment the family-controls entitlement in `project.yml` (2 places) + `xcodegen generate`
- [ ] Test real blocking on device for a few days
- [ ] Both subscriptions created in App Store Connect + localized in FR
- [ ] Screenshots uploaded (EN + FR)
- [ ] Privacy URL + questionnaire filled
- [ ] Review notes pasted
- [ ] Archive & upload via Xcode (Product → Archive → Distribute App)
