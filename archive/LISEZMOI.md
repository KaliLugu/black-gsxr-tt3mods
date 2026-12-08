# Mod « Black GSX-R »

Passe la livrée des **cinq Suzuki GSX-R1000R** en couleur unie : noir `#141414` par défaut
(rendu `#101410` après compression DXT1). On garde un noir un peu relevé pour que les reflets et
le volume se voient encore.

| Code | Pilote | Option |
|---|---|---|
| `SZK001` | Michael Dunlop | `szk001` |
| `SZK002` | Shaun Anderson | `szk002` |
| `SZK003` | Forest Dunn | `szk003` |
| `SZK004` | Shaun Anderson (2023) | `szk004` |
| `SZK005` | Michael Evans (2023) | `szk005` |

Seule la texture de couleur du carénage (`FAIRBODY_D.PTX`, 4096×4096 DXT1, 11 niveaux de
mipmap) change. Les logos et les numéros disparaissent. Tout ce qui est peint sur cette même
texture prend la couleur aussi : bouchon de réservoir, petites pièces. Le reflet (`_M`), le
relief (`_N`), le cadre, la fourche, les roues et la bulle ne changent pas.

Mod au **format 2** ([docs/format-mod.md](../../../../docs/format-mod.md)) : ce dossier est
exactement le contenu de l'archive `black_gsxr-1.zip`. Il remplace `gsxr_noir` (format 1).

## Contenu

```
black_gsxr/
├── mod.toml       manifeste : options couleur et szk001 à szk005
├── LISEZMOI.md
├── icone.png      256 × 256
├── banniere.png   1280 × 320
├── setup.lua      installer : recalcule les textures choisies
└── lua/ptx.lua    remplissage d'une texture PTX DXT1 d'une couleur unie
```

## Ce que montre chaque partie

| Partie | Usage du format |
|---|---|
| pas de `fichiers/` | l'archive ne contient aucun fichier du jeu : les textures sont calculées à l'installation à partir de `ttm.fichiers.origine` (l'archive pèse quelques Ko, contre 55 Mo de textures livrées toutes faites au format 1) |
| `ttm.fichiers.ecrire` | la texture entière est remplacée : un autre mod qui écrit la même texture est en conflit, ce qui est voulu |
| `[options]` | `texte` (couleur, contrôlée par `setup.lua`) et `booleen` (une moto par option) |
| `[dll]` vide | ni DLL ajoutée ni module modifié |
| pas de `[jeu]` ni de `demarrer` | rien ne tourne en jeu : le mod marche avec tous les builds |
| `incompatibles` | `gsxr_noir` et `texture_gsxr_rouge` remplacent les mêmes textures |

## État

- Les textures noires sont **testées en jeu** (mod `gsxr_noir`, les cinq GSX-R noires).
- `setup.lua` n'a été exécuté par aucun hôte. Une copie en Perl de `lua/ptx.lua`, ligne pour
  ligne, appliquée aux textures d'origine avec la couleur par défaut, redonne à l'octet près les
  cinq textures testées.
- Les autres couleurs suivent le même calcul (couleur arrondie en RGB 5-6-5).

Sources des images et de la vérification : `../sources/`.
