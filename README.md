# Orca pour Unraid

Cette image communautaire pour Linux amd64 utilise le [paquet officiel](https://github.com/stablyai/orca/releases/latest) et conserve le lanceur, les outils et le trousseau de [l’image Unraid d’OriginalByteMe](https://github.com/OriginalByteMe/originalbyteme-unraid-apps/tree/main/orca). Le code source d’Orca reste chez son éditeur.

```sh
docker pull ghcr.io/harybo/orca-unraid:latest
```

## Mises à jour

[Toutes les quatre heures](https://github.com/Harybo/orca-unraid/actions/workflows/publish.yml), GitHub Actions consulte la dernière version stable. Le workflow vérifie le SHA-256 du paquet Debian, son nom, sa version et son architecture. Il lance le serveur dans un conteneur temporaire et vérifie l’interface web, la version du serveur, les droits du compte et le trousseau Electron. Après ces tests, il publie une étiquette de version et `latest` sur [GHCR](https://github.com/users/Harybo/packages/container/package/orca-unraid).

Le fichier [release.json](release.json) indique la version publiée et les empreintes de l’image et du paquet officiel. Son historique garde la trace des mises à jour. Si plusieurs versions sortent entre deux vérifications, seule la plus récente est retenue.

Dans l’onglet **Docker** d’Unraid, utiliser **Rechercher les mises à jour** puis appliquer celle d’Orca au moment choisi. La publication sur GitHub ne redémarre aucun serveur. Pour conserver une version, remplacer `latest` par son numéro sans le préfixe `v`. Sauvegarder les données avant un retour en arrière, car le format peut évoluer.

En cas d’échec, consulter l’onglet **Actions** du dépôt. Pour relancer une construction manuelle, choisir **Orca stable → Run workflow** sur `main`. L’option **Reconstruire** permet de remplacer les deux étiquettes même si elles correspondent déjà.

## Paramètres Unraid

| Paramètre | Valeur |
| --- | --- |
| Dépôt Docker | `ghcr.io/harybo/orca-unraid:latest` |
| Port du conteneur | `6768/tcp` |
| Données persistantes | `/home/orca` |
| Projets | `/projects` |
| Adresse annoncée aux clients | `ORCA_PAIRING_ADDRESS` |
| Utilisateur et groupe | `PUID` et `PGID` |

Conserver les autres volumes et variables du modèle existant. Pour limiter le service au réseau privé, conserver `ORCA_EXTRA_ARGS=--refuse-public`. Ne pas partager les liens d’association contenus dans les journaux. Aucun secret personnel, accès SSH au NAS ou fichier de configuration Unraid n’est nécessaire au workflow. Il publie avec le jeton éphémère de GitHub Actions.

### Persistance des terminaux

Si le journal affiche `STARTUP FAILED` et `ECONNREFUSED` sur `daemon-v75.sock`, le partage virtuel Unraid peut empêcher la connexion au service de terminaux. Si le profil est entièrement sur un seul pool et y reste en permanence, monter directement le dossier existant du pool sur `/home/orca`. Vérifier auparavant que tous les fichiers se trouvent bien à cet emplacement. Un chemin de pool vide créerait un nouveau profil.

## Maintenance

La base Unraid est fixée par son empreinte dans le Dockerfile. La mise à jour automatique couvre le paquet Orca. Pour renouveler Ubuntu, les outils et le lanceur, réviser aussi la version et l’empreinte de la base après vérification. Les modifications du Dockerfile ou du test sur `main` relancent la construction.

Après 60 jours sans activité sur un dépôt public, [GitHub peut suspendre le déclenchement planifié](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule). Chaque nouvelle image enregistrée dans `release.json` crée un commit. En cas de longue pause, vérifier **Actions → Orca stable** et réactiver le workflow si nécessaire.

Les paquets et outils intégrés restent soumis à leurs licences respectives, dont la [licence d’Orca](https://github.com/stablyai/orca/blob/main/LICENSE).
