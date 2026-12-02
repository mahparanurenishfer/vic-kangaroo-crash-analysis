"""Download the Victoria Road Crash Data tables used in this project
from the Department of Transport and Planning open data portal (CC BY 4.0)."""
import urllib.request
from pathlib import Path

BASE = ("https://opendata.transport.vic.gov.au/dataset/"
        "bb77800e-1857-4edc-bf9e-e188437a1c8e/resource/")
FILES = {
    "accident.csv": "20772c1a-8b19-424a-a733-eb84f725f611/download/accident.csv",
    "node.csv":     "466fd3b5-201b-42b5-b10d-e926324fa215/download/node.csv",
    "sub_dca.csv":  "41e4df8c-920e-4b01-93d2-b3d02c4b3c27/download/sub_dca.csv",
}
OUT = Path(__file__).resolve().parents[1] / "data"

def main():
    OUT.mkdir(exist_ok=True)
    for name, path in FILES.items():
        print(f"Downloading {name} ...")
        req = urllib.request.Request(BASE + path, headers={"User-Agent": "Mozilla/5.0"})
        (OUT / name).write_bytes(urllib.request.urlopen(req).read())
    print("Done. Files saved in", OUT)

if __name__ == "__main__":
    main()
