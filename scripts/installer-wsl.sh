#!/usr/bin/env bash
# Installation sans Docker pour une distribution WSL réservée à l'atelier.
set -euo pipefail

erreur() { printf '%s\n' "$*" >&2; exit 1; }
[[ $# == 1 && $1 == --accepter-licences ]] ||
    erreur "Usage : bash scripts/installer-wsl.sh --accepter-licences (SQL Server Developer et outils Microsoft)"
source /etc/os-release
[[ $ID == fedora && $VERSION_ID == 43 && $(uname -m) == x86_64 && $(uname -r) == *microsoft* ]] ||
    erreur "Ce script vise Fedora 43 x86_64 sous WSL 2."
[[ $EUID == 0 && $(ps -p 1 -o comm=) == systemd ]] ||
    erreur "Lancez le script comme root dans WSL avec systemd activé."

cd "$(dirname "$0")/.."
export PATH=/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT

ajouter_depot() {
    local cible="/etc/yum.repos.d/$1.repo"
    if [[ ! -e $cible ]]; then
        curl -fsSL "https://packages.microsoft.com/config/rhel/9/$2.repo" -o "$temp/depot"
        install -m 644 "$temp/depot" "$cible"
    fi
}
ajouter_depot microsoft-prod prod
ajouter_depot mssql-server-2022 mssql-server-2022
ACCEPT_EULA=Y dnf install -y powershell msodbcsql18 mssql-tools18 mssql-server unixODBC python3-pip git

flyway=/opt/flyway-13.13.0
if [[ ! -e $flyway ]]; then
    curl -fsSL https://download.red-gate.com/maven/release/com/redgate/flyway/flyway-commandline/13.13.0/flyway-commandline-13.13.0-linux-x64.tar.gz -o "$temp/flyway.tgz"
    tar --no-same-owner -xzf "$temp/flyway.tgz" -C "$temp"
    mv -T "$temp/flyway-13.13.0" "$flyway"
fi
venv=/root/.venvs/atelier-ghcp
[[ -x $venv/bin/python ]] || python3 -m venv "$venv"
"$venv/bin/python" -m pip install -r requirements-dev.txt
export PATH="$venv/bin:$flyway:/opt/mssql-tools18/bin:$PATH"
flyway --version

if [[ -f /root/.atelier-sa && $(stat -c '%u:%a' /root/.atelier-sa) == 0:600 && ! -L /root/.atelier-sa ]]; then
    IFS= read -r secret < /root/.atelier-sa
else
    read -rsp "Mot de passe sa (existant, ou à créer sur une nouvelle instance) : " secret
    printf '\n'
fi
[[ -n $secret ]] || erreur "Le mot de passe sa est requis."
if ! systemctl is-active --quiet mssql-server && [[ ! -e /var/opt/mssql/data/master.mdf ]]; then
    [[ ! -s /var/opt/mssql/mssql.conf ]] ||
        erreur "Configuration SQL Server existante sans base système à l'emplacement attendu; aucune réinitialisation."
    /opt/mssql/bin/mssql-conf set network.ipaddress 127.0.0.1
    MSSQL_SA_PASSWORD="$secret" MSSQL_PID=Developer ACCEPT_EULA=Y /opt/mssql/bin/mssql-conf -n setup
fi
systemctl enable --now mssql-server
export SQL_SERVEUR=127.0.0.1,1433 SQL_UTILISATEUR=sa SQL_AUTHENTIFICATION=sql
SQLCMDPASSWORD="$secret" sqlcmd -S "$SQL_SERVEUR" -U sa -C -b -l 30 -Q 'SET NOCOUNT ON; SELECT @@VERSION'
CI=true SQL_MOT_DE_PASSE="$secret" pwsh -NoProfile ./scripts/valider.ps1 -Mode Local
