import sqlite3
import requests
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

API_KEY = "69020a4a92f0878f64c52e3adf0ec7a4"
DB_FILE = "movies_clean.sqlite"

SEARCH_URL = "https://api.themoviedb.org/3/search/movie"

# -----------------------------
# TMDB SEARCH WITH RETRIES
# -----------------------------
def search_tmdb(title, year=None, retries=3):
    params = {
        "api_key": API_KEY,
        "query": title,
        "language": "it-IT"
    }
    if year:
        params["year"] = year

    for attempt in range(retries):
        try:
            response = requests.get(SEARCH_URL, params=params, timeout=10)
            data = response.json()

            if "results" in data and len(data["results"]) > 0:
                return data["results"][0]["id"]
            return None

        except Exception as e:
            print(f"  ⚠️ Errore rete (tentativo {attempt+1}/{retries}): {e}")
            time.sleep(2)

    print("  ❌ Impossibile contattare TMDB dopo vari tentativi")
    return None


# -----------------------------
# PROCESS ONE MOVIE
# -----------------------------
def process_movie(movie):
    movie_id, title, release_date = movie
    year = release_date[:4] if release_date else None

    print(f"Cerco TMDB ID per: {title} ({year})...")

    tmdb_id = search_tmdb(title, year)

    return movie_id, tmdb_id


# -----------------------------
# MAIN
# -----------------------------
def main():
    conn = sqlite3.connect(DB_FILE)
    cur = conn.cursor()

    # Resume automatico: seleziona solo film senza tmdb_id
    cur.execute("SELECT id, title, releaseDate FROM movies")
    #cur.execute("SELECT id, title, releaseDate FROM movies WHERE id > 131052")
    movies = cur.fetchall()

    print(f"🎬 Film da aggiornare: {len(movies)}")

    # Parallelizzazione: 10 thread (puoi aumentare)
    with ThreadPoolExecutor(max_workers=25) as executor:
        futures = {executor.submit(process_movie, movie): movie for movie in movies}

        for future in as_completed(futures):
            movie_id, tmdb_id = future.result()

            if tmdb_id:
                try:
                    cur.execute("UPDATE movies SET tmdb_id = ? WHERE id = ?", (tmdb_id, movie_id))
                    conn.commit()
                    print(f"  ✔ Salvato TMDB ID {tmdb_id} per film {movie_id}")
                except sqlite3.IntegrityError:
                    print(f"  ⚠️ TMDB ID {tmdb_id} già assegnato. Salto.")
            else:
                print(f"  ✘ Nessun TMDB ID trovato per film {movie_id}")

    conn.close()
    print("🎉 Aggiornamento completato!")


if __name__ == "__main__":
    main()
