"""Connexion SQL Server réelle; chaque test s'exécute dans une transaction annulée."""

import os
from pathlib import Path
import re

import pyodbc
import pytest

RACINE = Path(__file__).resolve().parents[2]

# Jeu de départ connu, isolé dans une transaction annulée à la fin de chaque test.
PREPARER = """
SET NOCOUNT ON;
BEGIN TRANSACTION;
DELETE FROM dw.vente;
DELETE FROM stg.vente_brute;
INSERT INTO stg.vente_brute (numero_vente, date_vente, code_client, code_produit, quantite, prix_unitaire)
VALUES
(N'PY-001', N'2024-01-03', N'CLI-001', N'PRD-001', N'2', N'18.50'),
(N'PY-002', N'2024-02-05', N'CLI-002', N'PRD-002', N'3', N'21.00');
"""


def pytest_addoption(parser):
    parser.addoption(
        "--contrat-relance", choices=["doublons", "idempotent"], default="doublons",
        help="doublons : comportement actuel de main (ATL-2); idempotent : après correction d'ATL-2",
    )
    parser.addoption("--p95-max-ms", type=float, help="Budget p95 facultatif du test de performance")


def parametre(nom, defaut=None):
    """Variable d'environnement, sinon .env (clés SQL_* seulement), sinon valeur par défaut."""
    if os.environ.get(nom):
        return os.environ[nom]
    fichier = RACINE / ".env"
    if fichier.exists():
        for ligne in fichier.read_text(encoding="utf-8-sig").splitlines():
            cle, _, valeur = ligne.partition("=")
            if cle.strip() == nom and nom.startswith("SQL_") and valeur.strip():
                return valeur.strip().strip("\"'")
    return defaut


def pilote_odbc():
    pilotes = [d for d in pyodbc.drivers() if re.fullmatch(r"ODBC Driver \d+ for SQL Server", d)]
    if not pilotes:
        raise RuntimeError("Aucun « ODBC Driver NN for SQL Server » : installer Microsoft ODBC Driver 18")
    return max(pilotes, key=lambda d: int(re.search(r"\d+", d).group()))


@pytest.fixture(scope="session")
def connexion():
    serveur = parametre("SQL_SERVEUR")
    base = parametre("SQL_BASE", "brulerie_demo")
    if not serveur:
        raise RuntimeError("Définir SQL_SERVEUR dans .env (p. ex. .\\SQLEXPRESS ou localhost,1433)")
    if not base.startswith("brulerie_"):
        raise RuntimeError("SQL_BASE doit désigner une base de l'atelier (brulerie_*)")

    def protege(valeur):
        return "{" + valeur.replace("}", "}}") + "}"

    chaine = (f"DRIVER={protege(pilote_odbc())};SERVER={protege(serveur)};DATABASE={protege(base)};"
              "Encrypt=yes;TrustServerCertificate=yes;")
    utilisateur = parametre("SQL_UTILISATEUR")
    auth = (parametre("SQL_AUTHENTIFICATION") or ("sql" if utilisateur else "windows")).lower()
    if auth == "sql":
        chaine += f"UID={protege(utilisateur)};PWD={protege(parametre('SQL_MOT_DE_PASSE', ''))};"
    else:
        chaine += "Trusted_Connection=yes;"
    cn = pyodbc.connect(chaine, autocommit=True, timeout=15)
    cn.timeout = 60
    yield cn
    cn.close()


@pytest.fixture
def curseur(connexion):
    cur = connexion.cursor()
    cur.execute(PREPARER)
    yield cur
    # La procédure peut déjà avoir annulé la transaction après une erreur.
    cur.execute("IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;")
    cur.close()
