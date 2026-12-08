<#
.SYNOPSIS
    Prépare les dépendances Python, provisionne la base locale et exécute ses tests.
.DESCRIPTION
    Utilise une instance SQL Server locale, sqlcmd et Windows Authentication.
    Avec -InstallerPrerequis, installe d'abord avec Chocolatey les prérequis absents
    (SQL Server Express, sqlcmd, ODBC Driver 18, Python 3.12); exige alors un terminal administrateur.
    N'active pas TCP, ne redémarre aucun service et ne remplace jamais une base existante.
.EXAMPLE
    pwsh .\scripts\installer-local.ps1 -InstallerPrerequis
.EXAMPLE
    pwsh .\scripts\installer-local.ps1
.EXAMPLE
    pwsh .\scripts\installer-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_demo
#>
[CmdletBinding()]
param(
    [string]$Serveur = '.\SQLEXPRESS',
    [ValidatePattern('^brulerie_[A-Za-z0-9_]+$')]
    [string]$Base = 'brulerie_demo',
    [switch]$InstallerPrerequis
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$racine = Split-Path -Parent $PSScriptRoot

function Test-Python {
    # L'alias du Microsoft Store (WindowsApps\python.exe) existe sans Python réel : on l'exécute pour le vérifier.
    if (-not (Get-Command python -CommandType Application -ErrorAction SilentlyContinue)) { return $false }
    $preferencePrecedente = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & python -c 'import sys' 2>$null | Out-Null; return ($LASTEXITCODE -eq 0) }
    catch { return $false }
    finally { $ErrorActionPreference = $preferencePrecedente }
}

function Test-PiloteOdbc {
    $cle = 'HKLM:\SOFTWARE\ODBC\ODBCINST.INI\ODBC Drivers'
    if (-not (Test-Path $cle)) { return $false }
    return [bool]((Get-Item $cle).Property | Where-Object { $_ -match '^ODBC Driver (17|18) for SQL Server$' })
}

function Install-PrerequisChocolatey {
    $paquets = [Collections.Generic.List[string]]::new()
    if ($Serveur -match '^(\.|localhost|\(local\))\\SQLEXPRESS$' -and -not (Get-Service 'MSSQL$SQLEXPRESS' -ErrorAction SilentlyContinue)) {
        $paquets.Add('sql-server-express')
    }
    if (-not (Get-Command sqlcmd -CommandType Application -ErrorAction SilentlyContinue)) { $paquets.Add('sqlcmd') }
    if (-not (Test-PiloteOdbc)) { $paquets.Add('sqlserver-odbcdriver') }
    if (-not (Test-Python)) { $paquets.Add('python312') }

    if ($paquets.Count -eq 0) {
        Write-Host 'Prérequis déjà présents : aucune installation Chocolatey.'
        return
    }
    if (-not (Get-Command choco -CommandType Application -ErrorAction SilentlyContinue)) {
        throw "Chocolatey absent : installez-le (https://chocolatey.org/install), puis relancez. Paquets requis : $($paquets -join ' ')."
    }
    $identite = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not $identite.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Terminal administrateur requis pour installer : $($paquets -join ' '). Relancez pwsh en tant qu'administrateur, ou demandez aux TI : choco install $($paquets -join ' ') -y"
    }

    Write-Host "Installation Chocolatey : $($paquets -join ' ')..."
    & choco install @paquets -y --no-progress
    # 3010 et 1641 : installation réussie, redémarrage demandé.
    if ($LASTEXITCODE -notin 0, 1641, 3010) { throw "Installation Chocolatey échouée (code $LASTEXITCODE)." }
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Un redémarrage de Windows est demandé; la suite peut tout de même fonctionner.' }

    # Rend python et sqlcmd visibles sans ouvrir un nouveau terminal.
    $env:Path = @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine'),
        [Environment]::GetEnvironmentVariable('Path', 'User')
    ) -join ';'
}

if ($InstallerPrerequis) { Install-PrerequisChocolatey }

$python = if (Test-Python) { Get-Command python -CommandType Application | Select-Object -First 1 }
if (-not $python) { throw 'Python 3 absent : relancez avec -InstallerPrerequis (Chocolatey) ou installez python312.' }
if (-not (Get-Command sqlcmd -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd absent : relancez avec -InstallerPrerequis (Chocolatey) ou choco install sqlcmd.'
}

Write-Host 'Installation des dépendances Python épinglées...'
Push-Location $racine
try {
    & $python.Source -m pip install -r requirements-dev.txt
    if ($LASTEXITCODE -ne 0) { throw 'Installation des dépendances Python échouée.' }

    $odbc = & $python.Source -c "import pyodbc; print(max((d for d in pyodbc.drivers() if d.startswith('ODBC Driver')), key=lambda d: int(d.split()[2])))"
    if ($LASTEXITCODE -ne 0 -or -not $odbc) {
        throw 'Aucun pilote ODBC SQL Server détecté : installez Microsoft ODBC Driver 17 ou 18.'
    }
    Write-Host "Pilote détecté : $odbc"

    Write-Host "Provisionnement idempotent de $Base sur $Serveur (Windows Authentication)..."
    & (Join-Path $PSScriptRoot 'provisionner-local.ps1') -Serveur $Serveur -Base $Base -AuthentificationWindows
    if ($LASTEXITCODE -ne 0) { throw 'Provisionnement SQL échoué.' }

    $connexion = @('-S', $Serveur, '-E', '-C', '-b', '-I', '-f', '65001', '-d', $Base)
    foreach ($fichier in Get-ChildItem (Join-Path $racine 'tests\sql') -Filter 'test_*.sql' -File | Sort-Object Name) {
        Write-Host "Test SQL : $($fichier.Name)"
        & sqlcmd @connexion -i $fichier.FullName
        if ($LASTEXITCODE -ne 0) { throw "Échec du test SQL $($fichier.Name)." }
    }

    $variables = @{
        SQL_SERVEUR = $Serveur
        SQL_BASE = $Base
        SQL_AUTHENTIFICATION = 'windows'
        SQL_UTILISATEUR = $null
        SQL_MOT_DE_PASSE = $null
    }
    $precedentes = @{}
    foreach ($nom in $variables.Keys) {
        $precedentes[$nom] = [Environment]::GetEnvironmentVariable($nom)
        [Environment]::SetEnvironmentVariable($nom, $variables[$nom])
    }
    try {
        Write-Host 'Tests Python sur SQL Server réel...'
        & $python.Source -m pytest -q --tb=short
        if ($LASTEXITCODE -ne 0) { throw 'Tests Python échoués.' }
    }
    finally {
        foreach ($nom in $variables.Keys) {
            [Environment]::SetEnvironmentVariable($nom, $precedentes[$nom])
        }
    }
}
finally {
    Pop-Location
}

Write-Host "[OK] Environnement prêt. Connexion MSSQL/SSMS : $Serveur, base $Base."
