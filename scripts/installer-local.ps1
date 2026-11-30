<#
.SYNOPSIS
    Prépare les dépendances Python, provisionne la base locale et exécute ses tests.
.DESCRIPTION
    Utilise une instance SQL Server locale déjà installée, sqlcmd et Windows Authentication.
    N'active pas TCP, ne redémarre aucun service et ne remplace jamais une base existante.
.EXAMPLE
    pwsh .\scripts\installer-local.ps1
.EXAMPLE
    pwsh .\scripts\installer-local.ps1 -Serveur '.\SQLEXPRESS' -Base brulerie_demo
#>
[CmdletBinding()]
param(
    [string]$Serveur = '.\SQLEXPRESS',
    [ValidatePattern('^brulerie_[A-Za-z0-9_]+$')]
    [string]$Base = 'brulerie_demo'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$racine = Split-Path -Parent $PSScriptRoot

$python = Get-Command python -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $python) { throw 'Python 3 absent : installez-le depuis https://www.python.org/downloads/windows/.' }
if (-not (Get-Command sqlcmd -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd absent : installez-le avec winget install Microsoft.Sqlcmd.'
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
