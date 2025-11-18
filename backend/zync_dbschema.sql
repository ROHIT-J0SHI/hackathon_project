-- fulldbexport.sql
-- Schema setup for Zynk (intern management app) with ALL CAPS table names

CREATE DATABASE IF NOT EXISTS zynk_db
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE zynk_db;

SET FOREIGN_KEY_CHECKS = 0;

-- Drop tables if exist (for clean local re-runs)
DROP TABLE IF EXISTS INVOICES;
DROP TABLE IF EXISTS LEAVES;
DROP TABLE IF EXISTS ANNOUNCEMENTS;
DROP TABLE IF EXISTS INTERN_DETAILS;
DROP TABLE IF EXISTS USERS;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================
-- USERS
-- =========================
CREATE TABLE USERS (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(255)        NOT NULL,
    email           VARCHAR(255)        NOT NULL UNIQUE,
    password_hash   VARCHAR(255)        NOT NULL,
    role            ENUM('INTERN', 'HR') NOT NULL,
    created_at      TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================
-- INTERN_DETAILS
-- =========================
CREATE TABLE INTERN_DETAILS (
    id                      BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id                 BIGINT          NOT NULL,
    address                 TEXT,
    phone                   VARCHAR(50),
    start_date              DATE            NOT NULL,
    end_date                DATE            NOT NULL,
    stipend_amount          DECIMAL(10,2)   NOT NULL,
    stipend_type            ENUM('MONTHLY', 'DAILY') NOT NULL DEFAULT 'MONTHLY',
    pan_number              VARCHAR(20),
    aadhaar_number          VARCHAR(30),
    bank_name               VARCHAR(255),
    account_number          VARCHAR(50),
    ifsc_code               VARCHAR(20),
    branch_name             VARCHAR(255),
    signature_image_path    VARCHAR(500),

    CONSTRAINT fk_intern_details_user
        FOREIGN KEY (user_id) REFERENCES USERS(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT chk_intern_dates CHECK (start_date <= end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================
-- ANNOUNCEMENTS
-- =========================
CREATE TABLE ANNOUNCEMENTS (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    title           VARCHAR(255)    NOT NULL,
    message         TEXT            NOT NULL,
    created_by      BIGINT          NOT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valid_till      DATE,
    CONSTRAINT fk_announcements_created_by
        FOREIGN KEY (created_by) REFERENCES USERS(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================
-- LEAVES
-- =========================
CREATE TABLE LEAVES (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id         BIGINT          NOT NULL,
    leave_date      DATE            NOT NULL,
    status          ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    leave_type      ENUM('PAID', 'UNPAID') DEFAULT NULL,
    reason          TEXT,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    approved_by     BIGINT          NULL,

    CONSTRAINT fk_leaves_user
        FOREIGN KEY (user_id) REFERENCES USERS(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_leaves_approved_by
        FOREIGN KEY (approved_by) REFERENCES USERS(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_leaves_user_date ON LEAVES (user_id, leave_date);

-- =========================
-- INVOICES
-- =========================
CREATE TABLE INVOICES (
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id             BIGINT          NOT NULL,
    invoice_number      VARCHAR(50)     NOT NULL,
    invoice_date        DATE            NOT NULL,
    month               INT             NOT NULL,
    year                INT             NOT NULL,
    period_from         DATE            NOT NULL,
    period_till         DATE            NOT NULL,
    total_working_days  INT             NOT NULL,
    paid_leaves         INT             NOT NULL DEFAULT 0,
    unpaid_leaves       INT             NOT NULL DEFAULT 0,
    payable_days        INT             NOT NULL,
    stipend_amount      DECIMAL(10,2)   NOT NULL,
    total_amount        DECIMAL(10,2)   NOT NULL,
    amount_in_words     VARCHAR(500),
    status              ENUM('PENDING', 'APPROVED', 'PAID', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    remarks             TEXT,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_invoices_user
        FOREIGN KEY (user_id) REFERENCES USERS(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT chk_invoice_month CHECK (month >= 1 AND month <= 12),

    CONSTRAINT chk_invoice_days CHECK (
        total_working_days >= 0
        AND paid_leaves >= 0
        AND unpaid_leaves >= 0
        AND payable_days >= 0
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_invoices_user_month_year ON INVOICES (user_id, year, month);
CREATE INDEX idx_invoices_status_month_year ON INVOICES (status, year, month);

-- End of file

