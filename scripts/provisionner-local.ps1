<#
.SYNOPSIS
    Crée une base de démo locale (schéma, procédure, données d'exemple) pour MSSQL ou SSMS.
.DESCRIPTION
    Utilise seulement sqlcmd : ni Flyway, ni Java, ni TCP/IP requis (.\SQLEXPRESS fonctionne).
    Si la base existe déjà, rien n'est modifié. Si l'initialisation échoue, la base créée
    par ce lancement est supprimée. La table dw.vente reste vide : lancez
    EXEC etl.usp_charger_ventes; une seule fois (sur main, une relance crée des doublons, ATL-2).
    Connexion lue dans .env : SQL_SERVEUR, SQL_UTILISATEUR et SQL_MOT_DE_PASSE (sinon Windows).
.EXAMPLE
    pwsh ./scripts/provisionner-local.ps1 -Serveur '.\SQLEXPRESS'
#>
[CmdletBinding()]
param(
    [string]$Serveur,
    [ValidatePattern('^brulerie_[A-Za-z0-9_]+$')]
    [string]$Base = 'brulerie_demo',
    [switch]$AuthentificationWindows
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$racine = Split-Path -Parent $PSScriptRoot

$config = @{}
$fichierEnv = Join-Path $racine '.env'
if (-not $AuthentificationWindows -and (Test-Path -LiteralPath $fichierEnv)) {
    foreach ($ligne in Get-Content -LiteralPath $fichierEnv -Encoding UTF8) {
        if ($ligne -match '^\s*(SQL_[A-Z_]+)\s*=\s*(.+?)\s*$') { $config[$Matches[1]] = $Matches[2].Trim('"', "'") }
    }
}
if (-not $Serveur) { $Serveur = $config['SQL_SERVEUR'] }
if (-not $Serveur) { throw 'Indiquez -Serveur (p. ex. .\SQLEXPRESS) ou SQL_SERVEUR dans .env.' }
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd absent : https://learn.microsoft.com/sql/tools/sqlcmd/go-sqlcmd-utility'
}

$connexion = @('-S', $Serveur, '-C', '-b')
if (-not $AuthentificationWindows -and $config['SQL_UTILISATEUR'] -and $config['SQL_AUTHENTIFICATION'] -ne 'windows') {
    $connexion += @('-U', $config['SQL_UTILISATEUR'])
    $env:SQLCMDPASSWORD = $config['SQL_MOT_DE_PASSE']
}
else { $connexion += '-E' }

try {
    $existe = & sqlcmd @connexion -h -1 -Q "SET NOCOUNT ON; SELECT CASE WHEN DB_ID(N'$Base') IS NULL THEN 0 ELSE 1 END;"
    if ($LASTEXITCODE -ne 0) { throw "Connexion à $Serveur impossible." }
    if (($existe -join '').Trim() -eq '1') {
        $marque = & sqlcmd @connexion -d $Base -h -1 -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.extended_properties WHERE class = 0 AND name = N'atelier_ghcp_donnees' AND CONVERT(nvarchar(32), value) = N'provisionner-local';"
        if ($LASTEXITCODE -ne 0 -or ($marque -join '').Trim() -ne '1') {
            throw "Base existante non reconnue : $Base. Rien n'a été modifié. Choisissez un nouveau nom avec -Base."
        }
        Write-Host "La base $Base existe déjà sur $Serveur : rien n'a été modifié."
        return
    }

    & sqlcmd @connexion -Q "CREATE DATABASE [$Base];"
    if ($LASTEXITCODE -ne 0) { throw "Création de $Base impossible." }

    # Même ordre que Flyway : V<n> par numéro, puis objets R__, puis données d'exemple.
    $fichiers = @(Get-ChildItem (Join-Path $racine 'migrations') -Filter 'V*.sql' |
            Sort-Object { [int]($_.Name -replace '^V(\d+)__.*$', '$1') }) +
        @(Get-ChildItem (Join-Path $racine 'migrations') -Filter 'R__*.sql' | Sort-Object Name) +
        @(Get-ChildItem (Join-Path $racine 'donnees-exemple') -Filter 'R__*.sql' | Sort-Object Name)
    foreach ($fichier in $fichiers) {
        Write-Host "  $($fichier.Name)"
        & sqlcmd @connexion -d $Base -I -f 65001 -i $fichier.FullName
        if ($LASTEXITCODE -ne 0) {
            & sqlcmd @connexion -Q "ALTER DATABASE [$Base] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$Base];"
            throw "$($fichier.Name) a échoué : base $Base supprimée (créée par ce lancement)."
        }
    }
    & sqlcmd @connexion -d $Base -Q "EXEC sys.sp_addextendedproperty @name=N'atelier_ghcp_donnees', @value=N'provisionner-local';"
    if ($LASTEXITCODE -ne 0) { throw "Impossible de marquer $Base comme base de l'atelier. Vérifiez la base dans SSMS." }
    Write-Host "[OK] Base $Base prête sur $Serveur. Premier chargement : EXEC etl.usp_charger_ventes;"
}
finally {
    Remove-Item env:SQLCMDPASSWORD -ErrorAction SilentlyContinue
}
