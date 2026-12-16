# Plan commun (référence pour le rapport, les slides et le guide) — version du 16/12/2026

## Contrainte
Échéance ferme : dimanche 20/12/2026 à minuit. Temps disponible PAR MEMBRE : mer. 16 : 2 h ; jeu. 17 : 2 h ;
ven. 18 : 2 h ; sam. 19 : 4 h ; dim. 20 : 6 h (16 h chacun). L'équipe n'a presque rien lu : tout doit être
directement actionnable. Plus de QCM ni de questions de contrôle.

## Rôles (inchangés)
- M1 (\mUn) : introduction, ch.1 Étude préliminaire, ch.2 Besoins fonctionnels. Intégrateur du rapport (compile, dépose).
- M2 (\mDeux) : ch.3 Besoins techniques, ch.5 Conception générique.
- M3 (\mTrois) : ch.4 Analyse (catégories, modèle statique, modèle dynamique).
- M4 (\mQuatre) : ch.6 Conception préliminaire, ch.7 Conception détaillée + stockage, conclusion. Monteur de la vidéo.
Noms : sources/commun/equipe.tex (macros \mUn \mDeux \mTrois \mQuatre), à remplir une seule fois.

## Diagrammes à redessiner dans le logiciel UML (Enterprise Architect conseillé par l'enseignante)
Sources PlantUML et PNG de référence dans diagrammes/. Chacun redessine ceux de sa partie (montrés dans la vidéo) :
- M1 : ch1_da_declaration (diagramme d'activités), ch2_dcu_declaration (cas d'utilisation)
- M2 : ch3_deploiement, ch3_cas_techniques, ch5_frameworks
- M3 : ch4_categories, ch4_dc_declarations, ch4_ds_deposer, ch4_det_declaration
- M4 : ch7_dc_detaille, ch7_dc_technique
Un seul fichier projet EA partagé (Projet7_SimplDGI.qea), un paquetage par chapitre.

## Déroulé de la vidéo (≤ 10 min) : slides + démonstrations dans le logiciel UML
Les durées de référence sont celles du guide (GUIDE_EQUIPE.pdf, partie Vidéo) : démos de 15 s, total 8 min 55,
soit environ 9 min 15 à 9 min 30 avec les changements de fenêtre. Le tableau ci-dessous donne l'ordre et les intervenants.
| N° | Titre de la diapositive | Qui | Durée | Démo logiciel juste après |
|---|---|---|---|---|
| 1 | Téléservices Simpl-DGI (titre, équipe) | tous | 0:25 | |
| 2 | Simpl-DGI et objectifs de la plateforme | M1 | 0:30 | |
| 3 | Démarche : rétro-ingénierie puis 2TUP | M1 | 0:30 | |
| 4 | Étude préliminaire : modules et acteurs | M1 | 0:30 | ch1_da_declaration (0:20) |
| 5 | Besoins fonctionnels : cas d'utilisation et classes candidates | M1 | 0:25 | ch2_dcu_declaration (0:20) |
| 6 | Besoins techniques : exigences et couches | M2 | 0:35 | |
| 7 | Architecture matérielle proposée | M2 | 0:30 | ch3_deploiement (0:20) |
| 8 | Conception générique : frameworks et patrons | M2 | 0:35 | ch5_frameworks (0:20) |
| 9 | Analyse : découpage en catégories | M3 | 0:25 | ch4_categories (0:15) |
| 10 | Modèle statique | M3 | 0:25 | ch4_dc_declarations (0:20) |
| 11 | Modèle dynamique : séquence « Déposer une déclaration » | M3 | 0:25 | ch4_ds_deposer (0:15) |
| 12 | Cycle de vie d'une déclaration | M3 | 0:20 | ch4_det_declaration (0:15) |
| 13 | Conception préliminaire : interfaces utilisateur | M4 | 0:30 | |
| 14 | Conception détaillée : classes et patron État | M4 | 0:35 | ch7_dc_detaille (0:20) |
| 15 | Conception du stockage des données | M4 | 0:30 | |
| 16 | Conclusion et perspectives | M4 puis tous | 0:35 | |
Durées ci-dessus = première estimation, remplacée par le minutage du guide (8:55).

## Charte « style académique sobre, pas de style IA » (pour TOUS les livrables)
- Mise en page de rapport universitaire classique : titres noirs, police à empattement (Latin Modern ou newtx/Times),
  tableaux booktabs, figures numérotées avec légende, pas de boîtes colorées, pas d'icônes ni d'emoji, pas de
  dégradés, une seule couleur d'accent au plus (gris foncé ou bleu très sobre), diagrammes en noir et blanc.
- Écriture : prose simple en « nous », phrases complètes, paragraphes plutôt que listes à puces en cascade,
  pas de tiret cadratin ni demi-cadratin comme ponctuation, pas de gras au milieu des phrases (sauf termes définis
  une fois), pas de formules toutes faites (« Il est important de noter », « En résumé », « Points clés »,
  « plongeons », « robuste », « crucial », « essentiel », triades systématiques, questions rhétoriques).
- Pas de QCM, pas de mini-tâches.
