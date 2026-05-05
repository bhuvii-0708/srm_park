import hashlib
import re
import math
import secrets
from functools import wraps
from flask import session, redirect, url_for, flash, current_app
from db import qry, run


# ── Password hashing ──────────────────────────────────────────────────────────
def hp(pw: str) -> str:
    return hashlib.sha256(pw.encode()).hexdigest()


# ── Auth decorators ───────────────────────────────────────────────────────────
def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if "uid" not in session:
            return redirect(url_for("auth.login"))
        from datetime import datetime
        u = qry(
            "SELECT is_banned, ban_type, ban_expiry FROM users WHERE id=%s",
            (session["uid"],), one=True
        )
        if u and u["is_banned"]:
            if (u["ban_type"] == "temporary"
                    and u["ban_expiry"]
                    and u["ban_expiry"] < datetime.now()):
                run(
                    "UPDATE users SET is_banned=0, ban_type=NULL, ban_expiry=NULL WHERE id=%s",
                    (session["uid"],)
                )
            else:
                session.clear()
                flash("Your account has been banned. Contact admin.", "danger")
                return redirect(url_for("auth.login"))
        return f(*args, **kwargs)
    return decorated


def role_req(*roles):
    def decorator(f):
        @wraps(f)
        def decorated(*args, **kwargs):
            if session.get("role") not in roles:
                flash("Access denied.", "danger")
                return redirect(url_for("main.dashboard"))
            return f(*args, **kwargs)
        return decorated
    return decorator


def admin_req(f):
    return login_required(role_req("admin")(f))


def sec_req(f):
    return login_required(role_req("admin", "security")(f))


# ── Validators ────────────────────────────────────────────────────────────────
_PLATE = re.compile(r"^[A-Z]{2}[0-9]{2}[A-Z]{2}[0-9]{4}$")
_EMAIL = re.compile(r"^[\w.+-]+@srmist\.edu\.in$")
_PHONE = re.compile(r"^[0-9]{10}$")


def ok_plate(p: str) -> bool:
    return bool(_PLATE.match(p.upper().replace(" ", "")))


def ok_email(e: str) -> bool:
    return bool(_EMAIL.match(e.lower()))


def ok_phone(ph: str) -> bool:
    return bool(_PHONE.match(str(ph).strip()))


# ── Geo-fence ────────────────────────────────────────────────────────────────
def _haversine(la1, lo1, la2, lo2) -> float:
    R = 6_371_000
    phi1, phi2 = math.radians(la1), math.radians(la2)
    dlat = math.radians(la2 - la1)
    dlng = math.radians(lo2 - lo1)
    a = (math.sin(dlat / 2) ** 2
         + math.cos(phi1) * math.cos(phi2) * math.sin(dlng / 2) ** 2)
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def near_campus(lat: float, lng: float):
    cfg = current_app.config
    dist = _haversine(cfg["CAMPUS_LAT"], cfg["CAMPUS_LNG"], lat, lng)
    return dist, dist <= cfg["GEO_FENCE_M"]


# ── Parking Behavior Score ────────────────────────────────────────────────────
def add_pbs(uid: int, pts: int, reason: str, etype: str, ref=None):
    row = qry("SELECT current_score FROM pbs_scores WHERE user_id=%s", (uid,), one=True)
    cur = row["current_score"] if row else 100
    if not row:
        run("INSERT IGNORE INTO pbs_scores(user_id) VALUES(%s)", (uid,))

    new_score = max(0, min(150, cur + pts))
    tier = (
        "gold"    if new_score >= 80 else
        "silver"  if new_score >= 60 else
        "bronze"  if new_score >= 40 else
        "red"     if new_score >= 20 else
        "blocked"
    )
    adv_hours = {"gold": 48, "silver": 24, "bronze": 2}.get(tier, 0)
    col = "life_plus" if pts > 0 else "life_minus"

    run(
        "UPDATE pbs_scores SET current_score=%s, tier=%s, adv_hours=%s, "
        "updated=NOW(), " + col + "=" + col + "+%s WHERE user_id=%s",
        (new_score, tier, adv_hours, abs(pts), uid)
    )
    run(
        "INSERT INTO pbs_tx(user_id, pts, after_score, reason, etype, ref_id) "
        "VALUES(%s,%s,%s,%s,%s,%s)",
        (uid, pts, new_score, reason, etype, ref)
    )
    return new_score, tier


# ── Lot access filter ─────────────────────────────────────────────────────────
def lots_for_role(role: str):
    allowed = current_app.config["LOT_ACCESS"].get(role, ["common"])
    placeholders = ", ".join(["%s"] * len(allowed))
    return qry(
        "SELECT * FROM lots WHERE lot_type IN (" + placeholders + ") AND is_active=1",
        tuple(allowed)
    )


# ── Secure token ──────────────────────────────────────────────────────────────
def gen_token() -> str:
    return secrets.token_urlsafe(32)


# ── QR code ───────────────────────────────────────────────────────────────────
# Imported lazily so Pylance does not flag it when the package is not yet
# installed.  Run:  pip install "qrcode[pil]" Pillow
def make_qr(data: str) -> str:
    """Return a base-64-encoded PNG of a QR code for *data*."""
    try:
        import qrcode as _qrcode          # type: ignore[import]
        import io
        import base64
    except ImportError as exc:
        raise RuntimeError(
            "qrcode is not installed.  Run: pip install \"qrcode[pil]\" Pillow"
        ) from exc

    qr = _qrcode.QRCode(box_size=6, border=2)
    qr.add_data(data)
    qr.make(fit=True)
    img = qr.make_image(fill_color="#1B2A4A", back_color="white")
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return base64.b64encode(buf.getvalue()).decode()