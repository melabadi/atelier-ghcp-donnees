"""Latence mesurée côté client et plan d'exécution réel; descriptif, pas une preuve de production.

Lancer : python -m pytest -m performance -s  (budget facultatif : --p95-max-ms=500)
"""

from collections import Counter
import json
import math
import statistics
import time
import xml.etree.ElementTree as ET

import pytest

from conftest import RACINE
from test_charger_ventes import CHARGER, charger

LIGNES = 10_000
ECHAUFFEMENTS = 2
REPETITIONS = 20
NS = {"p": "http://schemas.microsoft.com/sqlserver/2004/07/showplan"}

# Volume déterministe : LIGNES ventes valides générées sans table système.
VOLUME = """
DELETE FROM stg.vente_brute;
WITH c AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS d(n)),
nombres AS (
    SELECT TOP (?) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM c AS a CROSS JOIN c AS b CROSS JOIN c AS d CROSS JOIN c AS e CROSS JOIN c AS f
)
INSERT INTO stg.vente_brute (numero_vente, date_vente, code_client, code_produit, quantite, prix_unitaire)
SELECT N'PY-' + CONVERT(NVARCHAR(12), n), N'2024-01-03', N'CLI-001', N'PRD-001', N'2', N'18.50'
FROM nombres;
UPDATE STATISTICS stg.vente_brute WITH FULLSCAN;
"""


def resumer_plan(xml):
    operateurs = []
    for noeud in ET.fromstring(xml).findall(".//p:RelOp", NS):
        compteurs = noeud.findall("./p:RunTimeInformation/p:RunTimeCountersPerThread", NS)
        operateurs.append({
            "operateur": noeud.get("PhysicalOp"),
            "lignes_estimees": float(noeud.get("EstimateRows", "0")),
            "lignes_reelles": sum(float(c.get("ActualRows", "0")) for c in compteurs),
        })
    return {"types": dict(Counter(o["operateur"] for o in operateurs)), "operateurs": operateurs}


@pytest.mark.performance
def test_latence_et_plan(curseur, pytestconfig):
    curseur.execute(VOLUME, LIGNES)
    echantillons = []
    for i in range(ECHAUFFEMENTS + REPETITIONS):
        curseur.execute("DELETE FROM dw.vente;")
        debut = time.perf_counter()
        assert charger(curseur) == LIGNES
        if i >= ECHAUFFEMENTS:
            echantillons.append((time.perf_counter() - debut) * 1000)
    p95 = sorted(echantillons)[math.ceil(len(echantillons) * 0.95) - 1]

    # Plan réel : SET STATISTICS XML renvoie un jeu de résultats ShowPlanXML par instruction.
    curseur.execute("DELETE FROM dw.vente; SET STATISTICS XML ON;")
    plans = []
    try:
        curseur.execute(CHARGER)
        while True:
            if curseur.description:
                plans += [r[0] for r in curseur.fetchall() if isinstance(r[0], str) and "ShowPlanXML" in r[0]]
            if not curseur.nextset():
                break
    finally:
        curseur.execute("SET STATISTICS XML OFF;")
    assert plans, "Aucun plan réel : vérifier la permission SHOWPLAN"

    dossier = RACINE / "resultats-python"
    dossier.mkdir(exist_ok=True)
    for i, xml in enumerate(plans, 1):
        (dossier / f"chargement-{i}.sqlplan").write_text(xml, encoding="utf-8")
    mesures = {
        "sql_server": curseur.execute("SELECT CONVERT(NVARCHAR(128), SERVERPROPERTY('ProductVersion'));").fetchone()[0],
        "lignes": LIGNES,
        "repetitions": REPETITIONS,
        "mediane_ms": statistics.median(echantillons),
        "p95_ms": p95,
        "echantillons_ms": echantillons,
        "plans": [resumer_plan(xml) for xml in plans],
    }
    (dossier / "mesures.json").write_text(json.dumps(mesures, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"\nLatence : médiane {mesures['mediane_ms']:.2f} ms, p95 {p95:.2f} ms, {LIGNES} lignes; voir {dossier}")
    print("Opérateurs du plan :", [p["types"] for p in mesures["plans"]])

    budget = pytestconfig.getoption("--p95-max-ms")
    if budget is not None:
        assert p95 <= budget, f"p95 {p95:.2f} ms dépasse le budget de {budget} ms"
