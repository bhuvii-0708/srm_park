# 🅿 SRM PARK — Final Complete Release
### Intelligent Campus Parking Management System · SRMIST Kattankulathur

---

## ✅ What's Included (All Versions Combined)

| Version | Features Added |
|---------|---------------|
| v2.0    | Core parking, gate, PBS, geo-fence, overstay, ML, analytics, revalidation |
| v3.0    | Clean rebuild, predictions page, PBS upgrades, slot map, admin filters |
| v4.0    | Role-based lots, animated auth, visitor QR passes, VIP slots, vehicle bans, dept/year tracking, live clock, vehicle change requests, manual fines |

---

## 🚀 Quick Start

```bash
# 1. Install dependencies
pip install -r requirements.txt

# 2. Create database (MySQL)
mysql -u root -p < schema.sql

# 3. Train ML model
python models/train.py

# 4. Run
python app.py
# → http://localhost:5000
```

**Admin Login:** `admin@srmist.edu.in` / `Admin@123`

---

## 📁 Project Structure

```
srmpark_FINAL/
├── app.py                  # Flask app factory
├── config.py               # All settings, departments, lot access rules
├── db.py                   # MySQL connection + qry/run helpers
├── helpers.py              # Auth decorators, validators, PBS, QR generator
├── schema.sql              # Full DB schema + seed data (7 lots, admin user)
├── requirements.txt
│
├── routes/
│   ├── auth.py             # Login, register (with phone/dept/year)
│   ├── main.py             # Dashboard, predictions, reserve, vehicle, history
│   ├── admin.py            # Full admin: users, vehicles, fines, VIP, analytics
│   ├── visitor.py          # QR visitor pass management
│   ├── gate.py             # Entry/exit with role enforcement
│   └── api.py              # REST APIs: slots, heatmap, alerts, inside-now
│
├── models/
│   └── train.py            # Random Forest occupancy model
│
├── scheduler/
│   └── __init__.py         # Auto overstay detection, slot release jobs
│
├── static/
│   ├── style.css           # Full animated navy/gold theme
│   └── js/main.js          # Geofence, slot utilities
│
└── templates/
    ├── base.html           # Live clock, navbar, night mode banner
    ├── auth/               # Animated login + register with progress bar
    ├── main/               # Dashboard, predictions, slot map, vehicle, etc.
    ├── admin/              # 16 admin pages with filters
    ├── gate/               # Gate entry/exit + overnight
    └── visitor/            # QR pass list, pass detail, public scan page
```

---

## 🔑 Key Features

### 👤 Role-Based Parking Enforcement
- **Students** → STUDENT JAWA + STUDENT FAB + COMMON PLAZA only
- **Staff/Faculty** → STAFF BEL + STAFF AVENUE + COMMON PLAZA only
- **Visitors** → VISITOR GATE + COMMON PLAZA (admin-managed QR passes)
- **Admin/Security** → All lots

### 🤖 AI / ML Features
- Random Forest occupancy prediction (hour/day/month/lot)
- 24-hour per-lot forecast with bar charts
- Demand heatmap (30-day average by hour)
- Smart slot recommendation by vehicle type
- AI alert panel on dashboard (8-hour lookahead)

### 🎫 Smart Visitor Management
- Admin creates visitor pass (name, phone, purpose, host, vehicle, validity window)
- QR code auto-generated (base64 PNG)
- Public scan page `/visitor/scan/<token>` — no login required
- Auto-expiry enforcement, manual revoke

### ⭐ VIP Slot Reservation
- Admin reserves any slot with a label (RECTOR / DEAN-CSE / VC)
- VIP slots glow gold on slot map
- One-click release

### 🚫 Banning System
- **Permanent ban** — user or vehicle locked permanently
- **Temporary ban** — auto-expires after N days
- All bans require a reason (logged)
- Admin can issue manual fines with reason + due date

### 📊 Admin Dashboard
- **Inside Now** — live vehicles with filters: dept, lot, vehicle type, role, year, duration
- **Analytics** — dept-wise, vehicle-type, year-of-study, peak-hour charts
- **Vehicle Changes** — approve/reject user vehicle change requests
- Auto-refresh every 30 seconds

### 🔐 Registration
- SRMIST email only (@srmist.edu.in)
- Phone: exactly 10 digits (enforced client + server)
- Department dropdown (17 options)
- Year of study (for students)
- Visitors cannot self-register

### ⏱ Live Clock
- Ticking HH:MM:SS clock on every page (navbar + footer)
- Also shown on login/register pages

---

## 🗄 Database Parking Lots

| ID | Name | Type | Slots |
|----|------|------|-------|
| 1 | STUDENT JAWA | student | 60 |
| 2 | STUDENT FAB | student | 40 |
| 3 | STAFF BEL | staff | 50 |
| 4 | STAFF AVENUE | staff | 40 |
| 5 | VISITOR GATE | visitor | 20 |
| 6 | COMMON PLAZA | common | 20 |
| 7 | VIP ZONE | vip | 10 |

---

## 📦 Dependencies

```
Flask==3.0.3
mysql-connector-python==8.4.0
scikit-learn==1.4.2
numpy==1.26.4
pandas==2.2.2
APScheduler==3.10.4
qrcode[pil]==7.4.2
Pillow==10.3.0
```

---

*SRM PARK · SDG 11: Sustainable Smart Cities · SRMIST 2025*
