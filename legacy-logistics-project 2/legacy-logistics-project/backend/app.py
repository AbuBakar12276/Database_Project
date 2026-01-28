# backend/app.py
from fastapi import FastAPI, Request
import time
import psycopg2
import os
import json

app = FastAPI()
DB_URL = os.getenv("DATABASE_URL")

@app.middleware("http")
async def add_process_time_header(request: Request, call_next):
    start_time = time.time()
    response = await call_next(request)
    process_time = time.time() - start_time
    response.headers["X-Process-Time"] = str(process_time)
    return response

def get_db_connection():
    return psycopg2.connect(DB_URL)

@app.get("/")
def read_root():
    return {"message": "System Online. Performance: OPTIMIZED."}

# FIX 1: Use timestamp column with index
@app.get("/shipments/by-date")
def get_by_date(date: str):
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT * FROM shipments 
        WHERE created_at_ts >= %s::timestamp 
        AND created_at_ts < (%s::timestamp + interval '1 day')
    """, (date, date))
    rows = cur.fetchall()
    conn.close()
    return rows

# FIX 2: Use normalized drivers table
@app.get("/shipments/driver/{name}")
def get_by_driver(name: str):
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT s.* FROM shipments s
        JOIN drivers d ON s.driver_id = d.id
        WHERE d.name ILIKE %s
    """, (f"%{name}%",))
    rows = cur.fetchall()
    conn.close()
    return rows

# FIX 3: Use JSONB with GIN index
@app.get("/finance/high-value-invoices")
def get_high_value():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT * FROM finance_invoices 
        WHERE (raw_invoice_data->>'amount_cents')::int > 50000
    """)
    rows = cur.fetchall()
    conn.close()
    return rows

# Already optimized - don't change!
@app.get("/telemetry/truck/{plate}")
def get_truck_history(plate: str):
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("SELECT * FROM truck_telemetry WHERE truck_license_plate = %s ORDER BY timestamp DESC LIMIT 100", (plate,))
    rows = cur.fetchall()
    conn.close()
    return rows

# FIX 5: Use materialized view
@app.get("/analytics/daily-stats")
def get_stats():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("SELECT * FROM mv_daily_stats")
    rows = cur.fetchall()
    conn.close()
    return rows