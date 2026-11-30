"""Tests de comportement de etl.usp_charger_ventes sur SQL Server réel; aucune émulation."""

from decimal import Decimal

import pyodbc
import pytest

CHARGER = """
DECLARE @nb INT;
EXEC etl.usp_charger_ventes @nb_lignes_inserees = @nb OUTPUT;
SELECT @nb;
"""
INSERER = """
INSERT INTO stg.vente_brute (numero_vente, date_vente, code_client, code_produit, quantite, prix_unitaire)
VALUES (?, ?, ?, ?, ?, ?);
"""


def charger(cur):
    return cur.execute(CHARGER).fetchone()[0]


def compter(cur):
    return cur.execute("SELECT COUNT(*) FROM dw.vente WHERE numero_vente LIKE N'PY-%';").fetchone()[0]


def test_conversion_resolution_et_sortie(curseur):
    assert charger(curseur) == 2
    lignes = curseur.execute("""
        SELECT v.numero_vente, c.code_client, p.code_produit, v.quantite, v.prix_unitaire, v.montant,
               CONVERT(VARCHAR(10), v.date_vente, 23)
        FROM dw.vente AS v
        INNER JOIN dw.client AS c ON v.id_client = c.id_client
        INNER JOIN dw.produit AS p ON v.id_produit = p.id_produit
        ORDER BY v.numero_vente;
    """).fetchall()
    assert [tuple(ligne) for ligne in lignes] == [
        ("PY-001", "CLI-001", "PRD-001", 2, Decimal("18.50"), Decimal("37.00"), "2024-01-03"),
        ("PY-002", "CLI-002", "PRD-002", 3, Decimal("21.00"), Decimal("63.00"), "2024-02-05"),
    ]


@pytest.mark.parametrize(
    "date,client,produit,quantite,prix,numero",
    [
        ("date-invalide", "CLI-001", "PRD-001", "1", "10", "PY-INVALIDE"),
        ("2024-01-01", "CLI-999", "PRD-001", "1", "10", "PY-INVALIDE"),
        ("2024-01-01", "CLI-001", "PRD-999", "1", "10", "PY-INVALIDE"),
        ("2024-01-01", "CLI-001", "PRD-001", "texte", "10", "PY-INVALIDE"),
        ("2024-01-01", "CLI-001", "PRD-001", "1", "texte", "PY-INVALIDE"),
        ("2024-01-01", "CLI-001", "PRD-001", "1", "10", None),
    ],
)
def test_exclut_ligne_non_chargeable(curseur, date, client, produit, quantite, prix, numero):
    curseur.execute(INSERER, numero, date, client, produit, quantite, prix)
    assert charger(curseur) == 2


def test_source_vide(curseur):
    curseur.execute("DELETE FROM stg.vente_brute;")
    assert charger(curseur) == 0
    assert compter(curseur) == 0


def test_contrat_relance(curseur, pytestconfig):
    # main conserve le bogue ATL-2 (doublons); --contrat-relance=idempotent après sa correction.
    idempotent = pytestconfig.getoption("--contrat-relance") == "idempotent"
    assert charger(curseur) == 2
    assert charger(curseur) == (0 if idempotent else 2)
    assert compter(curseur) == (2 if idempotent else 4)


@pytest.mark.parametrize("quantite,prix", [("0", "10"), ("1", "-1")])
def test_erreur_contrainte_annule_tout(curseur, quantite, prix):
    curseur.execute(INSERER, "PY-ERREUR", "2024-01-01", "CLI-001", "PRD-001", quantite, prix)
    with pytest.raises(pyodbc.IntegrityError, match="547"):
        charger(curseur)
    assert curseur.execute("SELECT @@TRANCOUNT;").fetchone()[0] == 0
    assert compter(curseur) == 0
