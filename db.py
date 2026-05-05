import mysql.connector
from flask import g, current_app


def get_db():
    if "db" not in g:
        c = current_app.config
        g.db = mysql.connector.connect(
            host=c["DB_HOST"], user=c["DB_USER"],
            password=c["DB_PASSWORD"], database=c["DB_NAME"],
            autocommit=False, connection_timeout=10,
        )
    return g.db


def close_db(e=None):
    db = g.pop("db", None)
    if db and db.is_connected():
        db.close()


def get_conn():
    """Compatibility wrapper for routes that expect get_conn()."""
    return get_db()


def release_conn(conn):
    """
    Compatibility wrapper for routes that expect release_conn(conn).
    Avoid closing the request-scoped connection here; Flask teardown handles it.
    """
    if conn is None:
        return


def qry(sql, params=(), one=False):
    cur = get_db().cursor(dictionary=True)
    cur.execute(sql, params)
    result = cur.fetchone() if one else cur.fetchall()
    cur.close()
    return result


def run(sql, params=()):
    db  = get_db()
    cur = db.cursor()
    cur.execute(sql, params)
    db.commit()
    lid = cur.lastrowid
    cur.close()
    return lid
