-- ================================================================
--  SRM PARK — Razorpay Payment Migration  (fixed schema)
--  Run once:  mysql -u root -p mgm < payment_migration.sql
-- ================================================================

-- 1. Add payment_id column to overstay_fines
ALTER TABLE overstay_fines
  ADD COLUMN IF NOT EXISTS payment_id VARCHAR(60) NULL DEFAULT NULL
    COMMENT 'Razorpay payment ID after successful payment';

-- 2. Create payment_orders table
CREATE TABLE IF NOT EXISTS payment_orders (
  id                   INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  fine_id              INT              NOT NULL,
  razorpay_order_id    VARCHAR(60)      NOT NULL UNIQUE,
  razorpay_payment_id  VARCHAR(60)      NULL DEFAULT NULL,
  razorpay_signature   VARCHAR(128)     NULL DEFAULT NULL,
  amount               DECIMAL(10,2)    NOT NULL,
  status               ENUM('created','paid','failed') NOT NULL DEFAULT 'created',
  paid_at              DATETIME         NULL DEFAULT NULL,
  created_at           DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_fine_id    (fine_id),
  INDEX idx_order      (razorpay_order_id),
  INDEX idx_payment    (razorpay_payment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SELECT 'Migration complete ✓' AS status;