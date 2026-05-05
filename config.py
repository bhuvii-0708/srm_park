import os

class Config:
    SECRET_KEY  = os.environ.get("SECRET_KEY", "srmpark-v4-2025")

    # ── Razorpay Payment Gateway ───────────────────────────────────────────
    # Get these from: https://dashboard.razorpay.com → Settings → API Keys
    # Use TEST keys during development, LIVE keys in production
    RAZORPAY_KEY_ID      = os.environ.get("RAZORPAY_KEY_ID",      "rzp_test_SOLoSArHDavC0W")
    RAZORPAY_KEY_SECRET  = os.environ.get("RAZORPAY_KEY_SECRET",  "IDVf0GA105sP0y1XTL8L1QPv")
    # Set this in Razorpay Dashboard → Settings → Webhooks
    RAZORPAY_WEBHOOK_SECRET = os.environ.get("RAZORPAY_WEBHOOK_SECRET", "")
    DB_HOST     = os.environ.get("DB_HOST", "localhost")
    DB_USER     = os.environ.get("DB_USER", "root")
    DB_PASSWORD = os.environ.get("DB_PASSWORD", "bhuvi")
    DB_NAME     = "mgm"
    MODEL_PATH  = os.path.join(os.path.dirname(__file__), "models", "model.pkl")

    CAMPUS_LAT  = 12.8231
    CAMPUS_LNG  = 80.0444
    GEO_FENCE_M = 1000
    HOLD_MIN    = 15
    GRACE_MIN   = 30
    NIGHT_START = 22
    NIGHT_END   = 6
    FINE_TIERS  = {1: 50, 2: 100, 3: 200, 4: 500}

    DEPARTMENTS = [
        "Computer Science & Engineering",
        "Electronics & Communication Engineering",
        "Mechanical Engineering",
        "Civil Engineering",
        "Biotechnology",
        "Chemical Engineering",
        "Information Technology",
        "Artificial Intelligence & Data Science",
        "Electrical & Electronics Engineering",
        "Management Studies",
        "Architecture",
        "Law",
        "Medicine & Health Sciences",
        "Physics & Chemistry",
        "Mathematics",
        "Administration",
        "Other",
    ]

    LOT_ACCESS = {
        "student":  ["student", "common"],
        "staff":    ["staff",   "common"],
        "worker":   ["common"],
        "admin":    ["student", "staff", "visitor", "vip", "common"],
        "security": ["student", "staff", "visitor", "vip", "common"],
    }