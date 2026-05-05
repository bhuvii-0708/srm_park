# 🅿️ SRM PARK v2.0
## Parking Utility System with Predictive Algorithm
### SRM Institute of Science and Technology, Kattankulathur

---

## 🚀 Quick Start

### 1. Prerequisites
- Python 3.9+
- MySQL 8.x (or XAMPP)
- pip

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

### 3. Setup Database
```bash
# In MySQL:
mysql -u root -p < database/schema.sql
```

### 4. Configure Environment
Edit `config.py` or set environment variables:
```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=yourpassword
DB_NAME=srmpark
SECRET_KEY=your-secret-key
```

### 5. Train ML Model
```bash
python models/train_model.py
```

### 6. Run Application
```bash
python app.py
```
Visit: http://localhost:5000

---

## 👤 Default Admin Login
- **Email:** admin@srmist.edu.in
- **Password:** Admin@123

---

## 📁 Project Structure
```
srmpark/
├── app.py                  # Flask app factory + blueprint registration
├── config.py               # All configuration (DB, geo-fence, fines)
├── requirements.txt
├── README.md
│
├── blueprints/             # All Flask route modules
│   ├── auth_bp.py          # Login, register, logout
│   ├── parking_bp.py       # Dashboard, slot map, reservation, vehicle reg
│   ├── gate_bp.py          # Entry/exit logging (security role)
│   ├── ml_bp.py            # AI alerts, 8-hour forecast, model training
│   ├── admin_bp.py         # User management, approvals, audit logs
│   ├── overstay_bp.py      # Fine detection, fine management
│   ├── revalidation_bp.py  # Annual account revalidation
│   ├── geofence_bp.py      # 1 km geo-fence check API
│   ├── analytics_bp.py     # Occupancy, peak hours, zones, inactive users
│   ├── events_bp.py        # Event/exam reservation blocks
│   ├── vehicle_search_bp.py# Admin vehicle search + full history
│   ├── complaints_bp.py    # User complaints + admin resolution
│   ├── nightmode_bp.py     # Night security monitoring
│   ├── pbs_bp.py           # Parking Behavior Score
│   ├── ratings_bp.py       # Post-session star ratings
│   └── helpers.py          # Auth decorators, PBS, geo helpers
│
├── database/
│   ├── db.py               # MySQL connection + query helpers
│   └── schema.sql          # Complete 19-table schema + seed data
│
├── models/
│   └── train_model.py      # Random Forest training script
│
├── scheduler/
│   └── jobs.py             # Background jobs (APScheduler)
│
├── static/
│   ├── css/style.css       # Complete stylesheet (Navy/Gold theme)
│   └── js/main.js          # Frontend JS (auto-refresh, geo, toasts)
│
└── templates/
    ├── base.html           # Base layout + navbar + footer
    ├── auth/               # login.html, register.html
    ├── dashboard/          # home.html
    ├── parking/            # slot_map, reserve, my_reservations, history, register_vehicle
    ├── gate/               # gate.html, overnight.html
    ├── admin/              # home, users, analytics, find_vehicle, events, fines,
    │                       # complaints, pbs, logs, ratings, revalidations, slots
    └── user/               # fines, score, complaint, tickets, revalidate, rate
```

---

## 🔧 Feature Summary

| Feature | Route | Role |
|---------|-------|------|
| Login / Register | /login, /register | All |
| Live Slot Map | /parking/slots/<lot_id> | All |
| Reserve Slot (Geo-fenced) | /parking/reserve | All |
| Gate Entry/Exit | /gate | Security/Admin |
| AI Alerts (8h forecast) | /api/alerts | All |
| Overstay Detection | /api/overstay/check | Scheduler |
| My Fines | /user/fines | User |
| Annual Revalidation | /user/revalidate | User |
| Parking Behavior Score | /user/score | User |
| Complaints & Feedback | /user/complaint | User |
| Admin Dashboard | /admin | Admin |
| Analytics Dashboard | /admin/analytics | Admin |
| Event/Exam Blocking | /admin/events | Admin |
| Find Vehicle | /admin/find-vehicle | Admin |
| Night Security | /security/overnight | Security |
| Session Ratings | /user/rate/<log_id> | User |

---

## 🤖 ML Model Details
- **Algorithm:** Random Forest Regressor
- **Trees:** 200, Max Depth: 12
- **Features:** hour_of_day, day_of_week, month, lot_id
- **Target:** Occupancy percentage (0–100%)
- **MAE:** ~5.4% | **R²:** ~0.941
- **Model file:** models/srmpark_model.pkl

---

## 🗄️ Database (19 Tables)
**Original (9):** users, vehicles, parking_lots, parking_slots, reservations,
entry_exit_logs, occupancy_snapshots, vehicle_change_requests, admin_logs

**New v2.0 (10):** overstay_fines, account_revalidations, geo_reservation_logs,
admin_analytics_cache, event_blocks, overnight_vehicles, parking_behavior_scores,
pbs_transactions, complaints_feedback, session_ratings

---

## 📋 Tech Stack
- **Backend:** Python 3.x + Flask 3.0
- **Database:** MySQL 8.x (InnoDB, ACID transactions)
- **ML:** scikit-learn RandomForestRegressor
- **Scheduler:** APScheduler (background jobs)
- **Frontend:** HTML5 + CSS3 + Vanilla JS + Chart.js
- **Auth:** SHA-256 hashing + Flask sessions
- **Geo-fence:** Haversine formula (1 km radius)

---

**SDG 11 — Sustainable Cities & Communities**
*Eliminates 8.1 min average parking search time | Reduces 250 km unnecessary campus driving/day*
