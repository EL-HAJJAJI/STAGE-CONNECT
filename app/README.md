# StageConnect

Application Flutter en français pour explorer des stages et PFE et suivre les candidatures localement.

## Lancer l’application

```bash
flutter pub get
flutter run
```

## Parcours disponibles

- **Accueil** : indicateurs calculés depuis les candidatures, raccourcis, progression, offres récentes et échéances.
- **Explorer** : recherche par poste, entreprise, domaine et ville; filtres multi-sélection, durée, mode, type, publication et tri.
- **Détail d’une offre** : informations, missions, compétences, entreprise et création d’une candidature préremplie.
- **Entreprise** : profil de démonstration et offres associées. Aucune adresse de site web n’est inventée.
- **Candidatures** : filtres par statut, tri, historique chronologique, édition des notes et rappels, transitions et suppression.
- **Favoris** : recherche, filtre par domaine et retrait des offres enregistrées.
- **Analyses** : répartition des statuts, activité mensuelle et taux calculés sur les données présentes.

## Règles métier

- Une candidature ne peut référencer qu’une offre existante.
- Une seule candidature active est autorisée par offre; une nouvelle candidature peut être créée après clôture (acceptée/refusée).
- Depuis « Envoyée », les statuts possibles sont « Entretien », « Acceptée » ou « Refusée ».
- Depuis « Entretien », seuls « Acceptée » et « Refusée » sont possibles. Les statuts terminaux ne peuvent plus changer.
- Chaque changement de statut est ajouté à l’historique.

## Données et limites

Les entreprises et offres de démonstration sont fictives. Les données restent en mémoire et sont réinitialisées à la fermeture de l’application; aucun serveur, CV ou dossier réel n’est utilisé. Les rappels sont des indicateurs affichés dans l’application, pas des notifications système.

## Vérification

```bash
flutter analyze
flutter test
```
