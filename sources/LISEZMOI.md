# Sources de Black GSX-R

Ce qui sert à fabriquer ou contrôler `../archive/`. Le mod n'a pas de code natif.

| Fichier | Rôle |
|---|---|
| `images.pl` | dessine `icone.png` et `banniere.png` dans `../archive/` (Perl + Compress::Zlib) |
| `verifier.pl` | copie en Perl de `lua/ptx.lua` : l'applique aux textures d'origine et compare au résultat attendu |

```sh
perl images.pl
# ORIGINES : textures extraites du jeu (tools/pkgextract.pl d'open-kt) ;
# ATTENDUS : textures testées en jeu (mod gsxr_noir, format 1)
perl verifier.pl ORIGINES ATTENDUS [RRGGBB]
```

Les deux dossiers contiennent `WIN32/GRAPH/VEHICLES/SZK00n/TEXTURES/FAIRBODY_D.PTX`. Pour
extraire les originaux :

```sh
perl tools/pkgextract.pl TT3/WIN32/PKG/CHUNK_0/CHUNK_0_PART0001.PKG out '^WIN32\\GRAPH\\VEHICLES\\SZK00\d\\TEXTURES\\'
```

Archive : depuis `../archive/`, zipper le contenu (avec `mod.toml` à la racine) en
`black_gsxr-<version>.zip`.
