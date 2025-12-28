import csv
import sqlite3

CSV_FILE = "TMDB IMDB Movies Dataset.csv"
DB_FILE = "movies_clean.sqlite"

conn = sqlite3.connect(DB_FILE)
cur = conn.cursor()

# Tabella corretta
cur.execute("""
CREATE TABLE IF NOT EXISTS movies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tmdb_id TEXT UNIQUE,
    title TEXT NOT NULL,
    overview TEXT,
    releaseDate TEXT,
    voteAverage REAL,
    genres TEXT,
    cast TEXT,
    directors TEXT,
    keywords TEXT
)
""")

# Indici
cur.execute("CREATE INDEX IF NOT EXISTS idx_title ON movies(title)")
cur.execute("CREATE INDEX IF NOT EXISTS idx_tmdb_id ON movies(tmdb_id)")
cur.execute("CREATE INDEX IF NOT EXISTS idx_vote ON movies(voteAverage)")

conn.commit()

# Import con deduplicazione
seen_ids = set()
rows = []
count = 0
unique_count = 0

print("🚀 Inizio import con deduplicazione...")

with open(CSV_FILE, newline='', encoding="utf-8") as csvfile:
    reader = csv.DictReader(csvfile)
    
    for row in reader:
        count += 1
        tmdb_id = row.get("id", "").strip()
        
        # Salta duplicati o ID vuoti
        if not tmdb_id or tmdb_id in seen_ids:
            continue
            
        seen_ids.add(tmdb_id)
        
        # ✅ 9 VALORI per 9 colonne (ESCLUSA id AUTOINCREMENT)
        movie = (
            tmdb_id,                    # tmdb_id
            row.get("title", ""),       # title
            row.get("overview", ""),    # overview
            row.get("release_date", ""), # releaseDate
            float(row.get("vote_average", 0) or 0),  # voteAverage
            row.get("genres", ""),      # genres
            row.get("cast", ""),        # cast
            row.get("directors", ""),   # directors
            row.get("keywords", "")     # keywords
        )
        
        rows.append(movie)
        unique_count += 1
        
        # Batch ogni 1000
        if len(rows) >= 1000:
            cur.executemany("""
                INSERT INTO movies 
                (tmdb_id, title, overview, releaseDate, voteAverage, genres, cast, directors, keywords)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, rows)
            conn.commit()
            rows = []
            print(f"📊 {unique_count:,}/{count:,} univoci inseriti...")

# Ultime righe
if rows:
    cur.executemany("""
        INSERT INTO movies 
        (tmdb_id, title, overview, releaseDate, voteAverage, genres, cast, directors, keywords)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, rows)
    conn.commit()

conn.commit()
conn.close()

print(f"🎉 SUCCESSO!")
print(f"📈 Totale record: {count:,}")
print(f"✅ Film univoci: {unique_count:,}")
print(f"💾 Database: {DB_FILE}")
