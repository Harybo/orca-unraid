#!/usr/bin/env bash
set -euo pipefail

image=${1:?image Docker requise}
version=${2:?version requise}

# Aucun volume de production. Le port aléatoire n'est accessible que localement.
id=$(docker run --detach --pull=never -p 127.0.0.1::6768 \
  -e ORCA_PAIRING_ADDRESS=127.0.0.1 -e ORCA_SERVE_RUNTIME=electron \
  -e ORCA_EXTRA_ARGS=--refuse-public -e PUID=1234 -e PGID=4321 "$image")
trap 'docker rm -f "$id" >/dev/null' EXIT
port=$(docker port "$id" 6768/tcp | cut -d: -f2)

# Une instance de test n'a pas de compte. Dans ce cas "auth status"
# renvoie le code 1 même avec un résultat JSON valide et un trousseau actif.
check_keychain() {
  local reply rc=0
  reply=$(timeout 10 docker exec -u orca "$id" /usr/bin/orca-ide auth status --json 2>/dev/null) || rc=$?
  jq -e --argjson rc "$rc" '
      .ok and .result.storage.kind == "os-keychain" and
      ($rc == 0 or ($rc == 1 and .result.state == "signed-out"))
    ' <<<"$reply" >/dev/null
}

# Ne jamais imprimer les journaux bruts, qui peuvent contenir un lien d'association.
for _ in {1..60}; do
  if [[ $(docker inspect -f '{{.State.Running}}' "$id") != true ]]; then
    echo "Le processus Orca s'est arrêté prématurément." >&2
    exit 1
  fi
  if curl -fs --max-time 3 "http://127.0.0.1:$port/web-index.html" | grep -i '<title>Orca Web</title>' >/dev/null &&
      timeout 10 docker exec -u orca "$id" /usr/bin/orca-ide status --json 2>/dev/null \
        | jq -e --arg v "$version" '.ok and .result.runtime.reachable and .result.runtime.appVersion == $v' >/dev/null &&
      check_keychain; then
    [[ $(docker exec "$id" id -u orca) == 1234 ]]
    [[ $(docker exec "$id" id -g orca) == 4321 ]]
    [[ $(docker exec -u orca "$id" /usr/bin/orca-ide --version) == "$version" ]]
    echo "Orca $version OK (serveur, interface web, UID/GID et trousseau)."
    exit 0
  fi
  sleep 2
done
echo "Le serveur ne répond pas dans le délai prévu." >&2
exit 1
