"""Small connectivity check; never prints the token."""
import json
import os
import urllib.error
import urllib.request
from pathlib import Path

env_path = Path(__file__).resolve().parents[1] / ".env"
entries = dict(line.split("=", 1) for line in env_path.read_text(encoding="utf-8").splitlines()
               if "=" in line and not line.startswith("#"))
token = entries.get("TMDB_READ_TOKEN", "")
if not token:
    raise SystemExit("TMDB_READ_TOKEN is missing")
request = urllib.request.Request(
    "https://api.themoviedb.org/3/movie/now_playing?language=ar-EG&page=1",
    headers={"Authorization": f"Bearer {token}", "accept": "application/json"},
)
try:
    with urllib.request.urlopen(request, timeout=20) as response:
        data = json.load(response)
        print(f"TMDB status={response.status}, movies={len(data.get('results', []))}")
except urllib.error.HTTPError as error:
    print(f"TMDB status={error.code}")
    raise SystemExit(1)
