# Projet 7 : Téléservices Simpl-DGI

Modélisation orientée objet des systèmes d'information, Pr. SAIDI Rajaa, INSEA, 2026-2027.
Rétro-ingénierie du portail Simpl-DGI de la Direction Générale des Impôts et modélisation UML selon la méthode 2TUP.

Échéance : dimanche 20 décembre 2026 à minuit (rapport sur Classroom, lien de la vidéo sur Classroom).

## Par où commencer

Lire **[GUIDE_EQUIPE.pdf](GUIDE_EQUIPE.pdf)**, et seulement lui. Il contient le planning des cinq jours,
les tâches communes, la partie de chaque membre (chapitres, diagrammes à redessiner, texte de la vidéo,
questions probables à l'exposé) et la check-list de dépôt.

## Contenu du dépôt

| Dossier ou fichier | Contenu |
|---|---|
| `GUIDE_EQUIPE.pdf` | Document principal de l'équipe |
| `livrables/Rapport_Projet7_SimplDGI.pdf` | Rapport à rendre (20 pages) |
| `livrables/Presentation_Projet7_SimplDGI.pdf` | Diapositives de la vidéo (16) |
| `diagrammes/` | Tous les diagrammes : source PlantUML (`.puml`), PDF et PNG. Modèles à redessiner dans Enterprise Architect ; y déposer le projet commun `Projet7_SimplDGI.qea` |
| `sources/` | Sources LaTeX du rapport, des diapositives et du guide ; `sources/commun/equipe.tex` contient les noms des membres |
| `outils/render.sh` | Régénère les diagrammes (`outils/render.sh` ou `outils/render.sh ch4_ds_deposer`) |
| `annexes/` | Documents de travail antérieurs, facultatifs : cours condensé, guide 2TUP détaillé, analyse du site, référentiel du modèle |

## Répartition

| Membre | Partie du rapport | Diagrammes à redessiner |
|---|---|---|
| M1 | Introduction, chapitres 1 et 2 ; intègre le rapport | `ch1_da_declaration`, `ch2_dcu_declaration` |
| M2 | Chapitres 3 et 5 | `ch3_deploiement`, `ch3_cas_techniques`, `ch5_frameworks` |
| M3 | Chapitre 4 | `ch4_categories`, `ch4_dc_declarations`, `ch4_ds_deposer`, `ch4_det_declaration` |
| M4 | Chapitres 6 et 7, conclusion ; monte la vidéo | `ch7_dc_detaille`, `ch7_dc_technique` |

## Mettre les noms et recompiler

1. Remplir `sources/commun/equipe.tex`.
2. Recompiler (pdflatex, deux passes) dans le dossier du document :
   `cd sources/rapport && pdflatex rapport.tex && pdflatex rapport.tex`, puis copier le PDF dans `livrables/`.
   Même chose pour `sources/presentation` et `sources/guide`. Sur Overleaf, importer tout le dépôt et
   compiler le fichier principal voulu.
