import csv
import hashlib
from pathlib import Path
from collections import Counter

# Racine du projet
ROOT = Path(__file__).resolve().parents[2]

SOURCE = ROOT / "dataset_clinica" / "cita.csv"
OUTPUT = ROOT / "dataset_clinica" / "fragments"

OUTPUT.mkdir(parents=True, exist_ok=True)

# Intervalles de dates : bornes inclusives
RANGES = {
    "a": ("2025-01-01", "2025-08-31"),
    "b": ("2025-09-01", "2026-04-30"),
    "c": ("2026-05-01", "2026-12-31"),
}

# Compteurs
range_counts = Counter()
hash_counts = Counter()
total = 0

# Ouverture des six fichiers de sortie
files = {}
writers = {}

try:
    for node in ("a", "b", "c"):
        for strategy in ("range", "hash"):
            path = OUTPUT / f"{strategy}_{node}.csv"
            f = path.open("w", newline="", encoding="utf-8")
            files[(strategy, node)] = f

    with SOURCE.open("r", newline="", encoding="utf-8-sig") as source:
        reader = csv.DictReader(source)

        required = {"ID_CITA", "FECHA"}
        if not required.issubset(set(reader.fieldnames or [])):
            raise ValueError(
                f"Colonnes manquantes. En-tetes trouves : {reader.fieldnames}"
            )

        # Écriture des en-têtes
        for key, f in files.items():
            writers[key] = csv.DictWriter(
                f,
                fieldnames=reader.fieldnames
            )
            writers[key].writeheader()

        for row in reader:
            cita_id = row["ID_CITA"].strip()
            fecha = row["FECHA"].strip()[:10]

            if not cita_id or not fecha:
                raise ValueError(f"Ligne invalide : {row}")

            # 1. Fragmentation par intervalle de dates
            range_node = None

            for node, (start, end) in RANGES.items():
                if start <= fecha <= end:
                    range_node = node
                    break

            if range_node is None:
                raise ValueError(
                    f"Date hors des intervalles prevus : {fecha}"
                )

            writers[("range", range_node)].writerow(row)
            range_counts[range_node] += 1

            # 2. Fragmentation par hachage SHA-256 de ID_CITA
            digest = hashlib.sha256(cita_id.encode("utf-8")).digest()
            hash_value = int.from_bytes(digest[:8], byteorder="big")
            hash_node = ("a", "b", "c")[hash_value % 3]

            writers[("hash", hash_node)].writerow(row)
            hash_counts[hash_node] += 1

            total += 1

finally:
    for f in files.values():
        f.close()

# Rapport
print("\n========== FRAGMENTATION TERMINEE ==========")
print(f"Total de rendez-vous lus : {total:,}")

print("\nFragmentation par intervalles :")
for node in ("a", "b", "c"):
    print(f"  Nodo {node.upper()} : {range_counts[node]:,}")

print("\nFragmentation par hachage SHA-256 :")
for node in ("a", "b", "c"):
    print(f"  Nodo {node.upper()} : {hash_counts[node]:,}")

print(f"\nFichiers generes dans : {OUTPUT}")

# Vérification du total
assert total == 1_000_000, (
    f"Le nombre de lignes attendu est 1 000 000, obtenu : {total}"
)

assert sum(range_counts.values()) == total
assert sum(hash_counts.values()) == total

print("\nVerification : OK, chaque strategie contient 1 000 000 lignes.")
