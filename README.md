# Orca pour Unraid

Cette image privée pour Linux amd64 utilise le [paquet officiel](https://github.com/stablyai/orca/releases/latest) et conserve le lanceur, les outils et le trousseau de [l’image Unraid d’OriginalByteMe](https://github.com/OriginalByteMe/originalbyteme-unraid-apps/tree/main/orca). Le code source d’Orca reste chez son éditeur.

## Mises à jour

[Toutes les quatre heures](https://github.com/Harybo/orca-unraid/actions/workflows/publish.yml), GitHub Actions consulte la dernière version stable. Le workflow vérifie le SHA-256 du paquet Debian, son nom, sa version et son architecture. Il lance le serveur dans un conteneur temporaire et vérifie l’interface web, la version du serveur, les droits du compte et le trousseau Electron. Après ces tests, il publie une étiquette de version et `latest` dans le [registre privé](https://github.com/users/Harybo/packages/container/package/orca-unraid).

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

Conserver les autres volumes et variables du modèle existant. Le registre privé nécessite une connexion Docker à GHCR disposant de `read:packages`. Aucun secret personnel, accès SSH au NAS ou fichier de configuration Unraid n’est nécessaire au workflow. Il publie avec le jeton éphémère de GitHub Actions.

## Transfert privé sans connexion GHCR sur le NAS

Le workflow manuel **Export privé pour Docker** récupère l’image `latest` déjà publiée et l’enregistre avec ses deux étiquettes. Il crée une archive privée `orca-docker` disponible pendant une journée. Elle contient uniquement l’image, son identifiant et son empreinte. Les données du NAS restent sur le NAS.

Après téléchargement et extraction, vérifier l’archive avec `sha256sum -c SHA256SUMS`, puis l’importer avec `docker load -i orca.tar.gz`. Comparer `docker image inspect -f '{{.Id}}' ghcr.io/harybo/orca-unraid:latest` à `image.id`. L’import seul laisse le conteneur actif en place. Il faut ensuite le recréer à partir de l’image importée en conservant ses paramètres, après sauvegarde. Sans accès GHCR sur le NAS, utiliser cette méthode à chaque mise à jour.

## Maintenance

La base Unraid est fixée par son empreinte dans le Dockerfile. La mise à jour automatique couvre le paquet Orca. Pour renouveler Ubuntu, les outils et le lanceur, réviser aussi la version et l’empreinte de la base après vérification. Les modifications du Dockerfile, du test ou du workflow sur `main` relancent la construction.

Les paquets et outils intégrés restent soumis à leurs licences respectives, dont la [licence d’Orca](https://github.com/stablyai/orca/blob/main/LICENSE).
