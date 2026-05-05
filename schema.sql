CREATE DATABASE IF NOT EXISTS mgm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mgm;

CREATE TABLE IF NOT EXISTS users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    pwd_hash      CHAR(64) NOT NULL,
    phone         CHAR(10) NOT NULL,
    role          ENUM('student','staff','worker','admin','security') DEFAULT 'student',
    department    VARCHAR(100),
    year_of_study TINYINT COMMENT '1-5 for students, NULL for others',
    is_banned     TINYINT(1) DEFAULT 0,
    ban_type      ENUM('permanent','temporary'),
    ban_expiry    DATETIME,
    ban_reason    VARCHAR(300),
    acc_status    ENUM('active','reval_pending','suspended') DEFAULT 'active',
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vehicles (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT NOT NULL,
    plate         VARCHAR(20) UNIQUE NOT NULL,
    model         VARCHAR(60),
    vehicle_type  ENUM('bike','car','heavy','ev') DEFAULT 'car',
    is_approved   TINYINT(1) DEFAULT 0,
    is_banned     TINYINT(1) DEFAULT 0,
    ban_type      ENUM('permanent','temporary'),
    ban_expiry    DATETIME,
    ban_reason    VARCHAR(300),
    approved_by   INT,
    approved_at   DATETIME,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- lot_type controls who can access
CREATE TABLE IF NOT EXISTS lots (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(60) NOT NULL,
    location    VARCHAR(150),
    total_slots INT NOT NULL,
    lot_type    ENUM('student','staff','visitor','vip','common') DEFAULT 'common',
    is_active   TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS slots (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    lot_id          INT NOT NULL,
    slot_no         VARCHAR(10) NOT NULL,
    status          ENUM('available','occupied','reserved','vip','maintenance') DEFAULT 'available',
    slot_type       ENUM('bike','car','heavy','ev','any') DEFAULT 'any',
    cur_vehicle     INT,
    vip_label       VARCHAR(80),
    vip_reserved_by INT,
    FOREIGN KEY (lot_id) REFERENCES lots(id)
);

CREATE TABLE IF NOT EXISTS reservations (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    slot_id    INT NOT NULL,
    lot_id     INT NOT NULL,
    booked_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    start_time DATETIME NOT NULL,
    end_time   DATETIME NOT NULL,
    hold_exp   DATETIME,
    status     ENUM('active','checked_in','cancelled','completed','no_show') DEFAULT 'active',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (slot_id) REFERENCES slots(id),
    FOREIGN KEY (lot_id)  REFERENCES lots(id)
);

CREATE TABLE IF NOT EXISTS gate_logs (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    slot_id    INT NOT NULL,
    lot_id     INT NOT NULL,
    res_id     INT,
    entry_time DATETIME NOT NULL,
    exit_time  DATETIME,
    duration_min INT,
    by_user    INT,
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    FOREIGN KEY (slot_id) REFERENCES slots(id),
    FOREIGN KEY (lot_id)  REFERENCES lots(id)
);

CREATE TABLE IF NOT EXISTS occ_snapshots (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    lot_id    INT NOT NULL,
    snap_time DATETIME NOT NULL,
    total     INT NOT NULL,
    occupied  INT NOT NULL,
    pct       FLOAT NOT NULL,
    FOREIGN KEY (lot_id) REFERENCES lots(id)
);

CREATE TABLE IF NOT EXISTS admin_logs (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    action   VARCHAR(100) NOT NULL,
    target_id INT,
    detail   TEXT,
    ts       DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS overstay_fines (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT NOT NULL,
    vehicle_id   INT NOT NULL,
    slot_id      INT NOT NULL,
    log_id       INT,
    overstay_min INT,
    tier         TINYINT NOT NULL DEFAULT 1,
    amount       DECIMAL(8,2) NOT NULL,
    reason       VARCHAR(300),
    due_date     DATE,
    fine_type    ENUM('overstay','manual') DEFAULT 'overstay',
    is_paid      TINYINT(1) DEFAULT 0,
    paid_at      DATETIME,
    issued_by    INT,
    detected_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS pbs_scores (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT UNIQUE NOT NULL,
    current_score INT DEFAULT 100,
    tier          ENUM('gold','silver','bronze','red','blocked') DEFAULT 'silver',
    adv_hours     INT DEFAULT 24,
    life_plus     INT DEFAULT 0,
    life_minus    INT DEFAULT 0,
    clean_days    INT DEFAULT 0,
    updated       DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS pbs_tx (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    pts         INT NOT NULL,
    after_score INT NOT NULL,
    reason      VARCHAR(150),
    etype       VARCHAR(50),
    ref_id      INT,
    ts          DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS revals (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT NOT NULL,
    reval_year   YEAR NOT NULL,
    status       ENUM('pending','submitted','approved','rejected') DEFAULT 'pending',
    submitted_at DATETIME,
    approved_at  DATETIME,
    approved_by  INT,
    deadline     DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS event_blocks (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    by_admin  INT NOT NULL,
    start_dt  DATETIME NOT NULL,
    end_dt    DATETIME NOT NULL,
    lot_ids   JSON NOT NULL,
    btype     ENUM('event','exam','maintenance','emergency') DEFAULT 'event',
    msg       TEXT,
    is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS overnight (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    slot_id    INT NOT NULL,
    log_id     INT NOT NULL,
    flagged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    cleared_at DATETIME,
    notes      TEXT
);

CREATE TABLE IF NOT EXISTS tickets (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    ticket_no    VARCHAR(20) UNIQUE NOT NULL,
    user_id      INT NOT NULL,
    ttype        ENUM('complaint','feedback','suggestion') DEFAULT 'complaint',
    category     VARCHAR(60),
    subject      VARCHAR(200),
    description  TEXT,
    priority     ENUM('low','medium','high','critical') DEFAULT 'medium',
    status       ENUM('open','in_progress','resolved','closed') DEFAULT 'open',
    resolution   TEXT,
    submitted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at  DATETIME,
    assigned_to  INT
);

CREATE TABLE IF NOT EXISTS ratings (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    user_id  INT NOT NULL,
    log_id   INT NOT NULL,
    lot_id   INT NOT NULL,
    overall  TINYINT,
    map_acc  TINYINT,
    safety   TINYINT,
    ease     TINYINT,
    comments TEXT,
    rated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Visitor passes (admin-created, QR-based)
CREATE TABLE IF NOT EXISTS visitor_passes (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    token           VARCHAR(80) UNIQUE NOT NULL,
    visitor_name    VARCHAR(100) NOT NULL,
    visitor_phone   CHAR(10),
    visitor_email   VARCHAR(100),
    purpose         VARCHAR(200),
    host_name       VARCHAR(100),
    host_dept       VARCHAR(100),
    vehicle_plate   VARCHAR(20),
    vehicle_type    ENUM('bike','car','heavy','ev') DEFAULT 'car',
    lot_id          INT NOT NULL,
    valid_from      DATETIME NOT NULL,
    valid_until     DATETIME NOT NULL,
    created_by      INT NOT NULL,
    is_used         TINYINT(1) DEFAULT 0,
    entry_time      DATETIME,
    exit_time       DATETIME,
    is_active       TINYINT(1) DEFAULT 1,
    FOREIGN KEY (lot_id) REFERENCES lots(id)
);

-- VIP slot reservations
CREATE TABLE IF NOT EXISTS vip_reservations (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    slot_id     INT NOT NULL,
    label       VARCHAR(100) NOT NULL,
    reserved_by INT NOT NULL,
    notes       TEXT,
    is_active   TINYINT(1) DEFAULT 1,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Vehicle change requests
CREATE TABLE IF NOT EXISTS vehicle_change_req (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    old_vehicle_id  INT,
    new_plate       VARCHAR(20) NOT NULL,
    new_model       VARCHAR(60),
    new_type        ENUM('bike','car','heavy','ev') DEFAULT 'car',
    reason          TEXT,
    status          ENUM('pending','approved','rejected') DEFAULT 'pending',
    reviewed_by     INT,
    reviewed_at     DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- geo logs
CREATE TABLE IF NOT EXISTS geo_logs (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    res_id        INT NOT NULL,
    lat           DECIMAL(10,7),
    lng           DECIMAL(10,7),
    dist_m        DECIMAL(8,2),
    in_fence      TINYINT(1),
    hold_exp      DATETIME,
    auto_released TINYINT(1) DEFAULT 0
);

-- ── Seed Data ─────────────────────────────────────────────────────────────────
INSERT IGNORE INTO lots(id,name,location,total_slots,lot_type) VALUES
(1,'STUDENT JAWA',  'Hostel Block — Students Only',     60, 'student'),
(2,'STUDENT FAB',   'FAB Block — Students Only',        40, 'student'),
(3,'STAFF BEL',     'BEL Road — Staff & Faculty Only',  50, 'staff'),
(4,'STAFF AVENUE',  'Avenue Road — Staff Only',         40, 'staff'),
(5,'VISITOR GATE',  'Main Gate — Visitors',             20, 'visitor'),
(6,'COMMON PLAZA',  'Central Plaza — All',              20, 'common'),
(7,'VIP ZONE',      'Admin Block — VIP Reserved',       10, 'vip');

-- Admin (password: Admin@123)
INSERT IGNORE INTO users(id,name,email,pwd_hash,phone,role,department)
VALUES(1,'SRM Admin','admin@srmist.edu.in',SHA2('Admin@123',256),'9999999999','admin','Administration');

INSERT IGNORE INTO pbs_scores(user_id,current_score,tier,adv_hours) VALUES(1,100,'gold',48);

DROP PROCEDURE IF EXISTS make_slots;
DELIMITER //
CREATE PROCEDURE make_slots()
BEGIN
  DECLARE i   INT DEFAULT 1;
  DECLARE s   INT;
  DECLARE pfx CHAR(3);
  DECLARE tot INT;
  DECLARE stype VARCHAR(10);
  WHILE i <= 7 DO
    SET pfx = ELT(i,'SJ','SF','SB','SA','VG','CP','VP');
    SELECT total_slots INTO tot FROM lots WHERE id=i;
    SET s = 1;
    WHILE s <= tot DO
      SET stype = CASE
        WHEN s <= FLOOR(tot*0.35) THEN 'bike'
        WHEN s <= FLOOR(tot*0.85) THEN 'car'
        WHEN s <= FLOOR(tot*0.95) THEN 'heavy'
        ELSE 'ev'
      END;
      INSERT IGNORE INTO slots(lot_id,slot_no,status,slot_type)
      VALUES(i, CONCAT(pfx,LPAD(s,2,'0')), 'available', stype);
      SET s = s+1;
    END WHILE;
    SET i = i+1;
  END WHILE;
END//
DELIMITER ;
CALL make_slots();
DROP PROCEDURE IF EXISTS make_slots;


-- ============================================================
-- SRM PARK v2.0 — MySQL Schema ADDITIONS
-- FILE: schema_additions_mysql.sql
--
-- Run this in MySQL Workbench or terminal.
-- This ADDS the 2 new tables to your EXISTING database.
-- It does NOT change or delete any of your existing 19 tables.
--
-- How to run:
--   mysql -u root -p srmpark_db < schema_additions_mysql.sql
-- OR paste into MySQL Workbench Query tab and press Ctrl+Shift+Enter
-- ============================================================

USE srmpark_db;

-- ── NEW TABLE 1: notifications ─────────────────────────────────────────────
-- Stores smart alerts for users: overstay warnings, fines, low availability etc.

CREATE TABLE IF NOT EXISTS notifications (
    id          INT             AUTO_INCREMENT PRIMARY KEY,
    user_id     INT             NOT NULL,
    type        VARCHAR(50)     NOT NULL,
    -- type values:
    --   overstay_warning   → vehicle approaching grace period end
    --   fine_created       → a fine was auto-issued
    --   low_availability   → a lot is almost full
    --   reservation_expiry → reservation starts in 15 min
    --   tier_change        → PBS tier went up or down
    --   manual             → admin sent a message
    title       VARCHAR(255)    NOT NULL,
    message     TEXT            NOT NULL,
    payload     JSON,           -- extra data (fine_id, lot_id, score etc.)
    is_read     TINYINT(1)      DEFAULT 0,
    created_at  DATETIME        DEFAULT NOW(),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_read (user_id, is_read),
    INDEX idx_created   (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── NEW TABLE 2: nav_logs ──────────────────────────────────────────────────
-- Records every time a user navigates to a parking lot via the map.
-- Useful for analytics and PBS bonus (+1 navigation arrived).

CREATE TABLE IF NOT EXISTS nav_logs (
    id              INT             AUTO_INCREMENT PRIMARY KEY,
    user_id         INT,            -- NULL = public/anonymous user
    from_lat        DECIMAL(10,7)   NOT NULL,
    from_lng        DECIMAL(10,7)   NOT NULL,
    dest_lot_id     INT             NOT NULL,
    dest_slot_id    INT,            -- NULL until slot is confirmed
    distance_m      DECIMAL(8,2),
    eta_minutes     DECIMAL(5,2),
    arrived         TINYINT(1)      DEFAULT 0,
    started_at      DATETIME        DEFAULT NOW(),
    arrived_at      DATETIME,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (dest_lot_id) REFERENCES lots(id),
    INDEX idx_user_nav (user_id),
    INDEX idx_started  (started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Verify your lots table has lat/lng columns ──────────────────────────────
-- If your lots table already has lat and lng columns, skip this.
-- If not, add them:

-- ALTER TABLE lots ADD COLUMN lat DECIMAL(10,7) DEFAULT 0.0;
-- ALTER TABLE lots ADD COLUMN lng DECIMAL(10,7) DEFAULT 0.0;

-- ── Update lot GPS coordinates (real SRMIST Kattankulathur coordinates) ─────
-- Run this to set the real GPS coordinates for your lots.
-- Adjust lot_name values to match exactly what you have in your lots table.

UPDATE lots SET lat = 12.8228, lng = 80.0430 WHERE lot_name = 'JAWA Student Parking';
UPDATE lots SET lat = 12.8221, lng = 80.0445 WHERE lot_name = 'FAB Student Parking';
UPDATE lots SET lat = 12.8235, lng = 80.0438 WHERE lot_name = 'BEL Staff Parking';
UPDATE lots SET lat = 12.8240, lng = 80.0425 WHERE lot_name = 'Avenue Staff Parking';
UPDATE lots SET lat = 12.8212, lng = 80.0444 WHERE lot_name = 'Main Gate Visitor';
UPDATE lots SET lat = 12.8230, lng = 80.0435 WHERE lot_name = 'Common Plaza Parking';
UPDATE lots SET lat = 12.8238, lng = 80.0432 WHERE lot_name = 'VIP Executive Zone';

-- Confirm the tables were created:
SHOW TABLES;
SELECT 'notifications table OK' AS status FROM notifications LIMIT 0;
SELECT 'nav_logs table OK'      AS status FROM nav_logs      LIMIT 0;
SELECT lot_name, lat, lng FROM lots;
-- ============================================================
-- SRM PARK v2.1 — MySQL Schema Additions
-- FILE: schema_v2_1_additions.sql
--
-- Run ONLY the parts you haven't run yet.
-- Safe to run multiple times (uses IF NOT EXISTS).
--
-- Run in MySQL Workbench:
--   Open Query tab → paste → Ctrl+Shift+Enter
-- ============================================================

USE srmpark_db;

-- ── TABLE 1: notifications (skip if already created) ─────────────
CREATE TABLE IF NOT EXISTS notifications (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT,                      -- NULL = broadcast to all
    type        VARCHAR(60)  NOT NULL,
    -- types: broadcast | event_block | parking_update | overstay_warning
    --         fine_created | low_availability | reservation_expiry | tier_change
    title       VARCHAR(255) NOT NULL,
    message     TEXT         NOT NULL,
    payload     JSON,
    is_read     TINYINT(1)   DEFAULT 0,
    is_broadcast TINYINT(1)  DEFAULT 0,   -- 1 = sent to all users
    sent_by_admin INT        DEFAULT NULL, -- admin id who sent broadcast
    created_at  DATETIME     DEFAULT NOW(),
    INDEX idx_user_read   (user_id, is_read),
    INDEX idx_broadcast   (is_broadcast, created_at),
    INDEX idx_created     (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── TABLE 2: nav_logs (skip if already created) ───────────────────
CREATE TABLE IF NOT EXISTS nav_logs (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT,
    from_lat      DECIMAL(10,7) NOT NULL,
    from_lng      DECIMAL(10,7) NOT NULL,
    dest_lot_id   INT           NOT NULL,
    dest_slot_id  INT,
    distance_m    DECIMAL(8,2),
    eta_minutes   DECIMAL(5,2),
    arrived       TINYINT(1)    DEFAULT 0,
    started_at    DATETIME      DEFAULT NOW(),
    arrived_at    DATETIME,
    INDEX idx_user_nav (user_id),
    INDEX idx_started  (started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── TABLE 3: parking_events (NEW — blocks a lot for an event) ─────
CREATE TABLE IF NOT EXISTS parking_events (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    lot_id        INT           NOT NULL,  -- which lot is blocked
    event_name    VARCHAR(255)  NOT NULL,  -- e.g. "Annual Day Ceremony"
    event_desc    TEXT,
    blocked_from  DATETIME      NOT NULL,
    blocked_until DATETIME      NOT NULL,
    notif_sent    TINYINT(1)    DEFAULT 0, -- 1 after broadcast has been sent
    created_by    INT,                     -- admin id
    created_at    DATETIME      DEFAULT NOW(),
    FOREIGN KEY (lot_id) REFERENCES lots(id),
    INDEX idx_blocked_time (blocked_from, blocked_until, notif_sent)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── TABLE 4: parking_status_log (tracks live parked user alerts) ──
-- Records when we last sent a "you are still parked" ping to a user.
CREATE TABLE IF NOT EXISTS parking_status_log (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT         NOT NULL,
    gate_log_id     INT         NOT NULL,
    last_notif_at   DATETIME    DEFAULT NOW(),
    notif_count     INT         DEFAULT 1,   -- how many pings sent so far
    UNIQUE KEY uq_user_log (user_id, gate_log_id),
    INDEX idx_last_notif (last_notif_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Add lat/lng to lots if not already there ─────────────────────
-- Run these ALTER statements only if the columns don't exist yet.
-- If you get "Duplicate column name" error, just skip these 2 lines.
ALTER TABLE lots ADD COLUMN IF NOT EXISTS lat DECIMAL(10,7) DEFAULT 12.8235;
ALTER TABLE lots ADD COLUMN IF NOT EXISTS lng DECIMAL(10,7) DEFAULT 80.0444;

-- ── Set real SRMIST GPS coordinates ───────────────────────────────
-- Adjust lot_name values to match exactly what you stored.
UPDATE lots SET lat=12.8228, lng=80.0430 WHERE lot_name LIKE '%JAWA%';
UPDATE lots SET lat=12.8221, lng=80.0445 WHERE lot_name LIKE '%FAB%';
UPDATE lots SET lat=12.8235, lng=80.0438 WHERE lot_name LIKE '%BEL%';
UPDATE lots SET lat=12.8240, lng=80.0425 WHERE lot_name LIKE '%Avenue%';
UPDATE lots SET lat=12.8212, lng=80.0444 WHERE lot_name LIKE '%Gate%' OR lot_name LIKE '%Visitor%';
UPDATE lots SET lat=12.8230, lng=80.0435 WHERE lot_name LIKE '%Plaza%' OR lot_name LIKE '%Common%';
UPDATE lots SET lat=12.8238, lng=80.0432 WHERE lot_name LIKE '%VIP%';

-- Confirm:
SELECT id, lot_name, lat, lng FROM lots;
SHOW TABLES;