
-- Shared invitation studios: all owners are the existing website customers.
CREATE TABLE IF NOT EXISTS studio_sessions (
  token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  expires_at BIGINT NOT NULL,
  KEY idx_studio_sessions_expiry (expires_at),
  FOREIGN KEY (user_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS studio_invitations (
  `id` CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
  `owner_id` INT UNSIGNED NOT NULL UNIQUE,
  `slug` VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  `draft_details` LONGTEXT NOT NULL,
  `published_details` LONGTEXT NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `published_version` INT UNSIGNED NULL,
  `updated_at` VARCHAR(30) NOT NULL,
  `admin_blocked` TINYINT(1) NOT NULL DEFAULT 0,
  `admin_notes` TEXT NULL,
  plan VARCHAR(10) NOT NULL DEFAULT 'free',
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS studio_guests (
  token CHAR(48) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  invitation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  name VARCHAR(150) NOT NULL,
  name_key VARCHAR(150) COLLATE utf8mb4_bin NOT NULL,
  status ENUM('pending','attending','declined') NOT NULL DEFAULT 'pending',
  replied_at VARCHAR(30) NULL,
  UNIQUE KEY uq_studio_guests_name (invitation_id,name_key),
  FOREIGN KEY (invitation_id) REFERENCES studio_invitations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS basic_invitations (
  `id` CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
  `owner_id` INT UNSIGNED NOT NULL UNIQUE,
  `slug` VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  `draft_details` LONGTEXT NOT NULL,
  `published_details` LONGTEXT NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `published_version` INT UNSIGNED NULL,
  `updated_at` VARCHAR(30) NOT NULL,
  `admin_blocked` TINYINT(1) NOT NULL DEFAULT 0,
  `admin_notes` TEXT NULL,
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS basic_guests (
  token CHAR(48) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  invitation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  name VARCHAR(150) NOT NULL,
  name_key VARCHAR(150) COLLATE utf8mb4_bin NOT NULL,
  status ENUM('pending','attending','declined') NOT NULL DEFAULT 'pending',
  replied_at VARCHAR(30) NULL,
  UNIQUE KEY uq_basic_guests_name (invitation_id,name_key),
  FOREIGN KEY (invitation_id) REFERENCES basic_invitations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS standard_invitations (
  `id` CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
  `owner_id` INT UNSIGNED NOT NULL UNIQUE,
  `slug` VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  `draft_details` LONGTEXT NOT NULL,
  `published_details` LONGTEXT NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `published_version` INT UNSIGNED NULL,
  `updated_at` VARCHAR(30) NOT NULL,
  `admin_blocked` TINYINT(1) NOT NULL DEFAULT 0,
  `admin_notes` TEXT NULL,
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS standard_guests (
  token CHAR(48) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  invitation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  name VARCHAR(150) NOT NULL,
  name_key VARCHAR(150) COLLATE utf8mb4_bin NOT NULL,
  status ENUM('pending','attending','declined') NOT NULL DEFAULT 'pending',
  replied_at VARCHAR(30) NULL,
  reply LONGTEXT NULL,
  UNIQUE KEY uq_standard_guests_name (invitation_id,name_key),
  FOREIGN KEY (invitation_id) REFERENCES standard_invitations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS premium_invitations (
  `id` CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
  `owner_id` INT UNSIGNED NOT NULL UNIQUE,
  `slug` VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  `draft_details` LONGTEXT NOT NULL,
  `published_details` LONGTEXT NULL,
  `version` INT UNSIGNED NOT NULL DEFAULT 1,
  `published_version` INT UNSIGNED NULL,
  `updated_at` VARCHAR(30) NOT NULL,
  `admin_blocked` TINYINT(1) NOT NULL DEFAULT 0,
  `admin_notes` TEXT NULL,
  password_hash VARCHAR(255) NULL,
  published_password_hash VARCHAR(255) NULL,
  views INT UNSIGNED NOT NULL DEFAULT 0,
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS premium_guests (
  token CHAR(48) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  invitation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  name VARCHAR(150) NOT NULL,
  name_key VARCHAR(150) COLLATE utf8mb4_bin NOT NULL,
  status ENUM('pending','attending','declined') NOT NULL DEFAULT 'pending',
  replied_at VARCHAR(30) NULL,
  reply LONGTEXT NULL,
  table_id VARCHAR(64) NOT NULL DEFAULT '',
  guest_group VARCHAR(100) NOT NULL DEFAULT '',
  notes TEXT NOT NULL DEFAULT '',
  opened_at VARCHAR(30) NULL,
  visits INT UNSIGNED NOT NULL DEFAULT 0,
  UNIQUE KEY uq_premium_guests_name (invitation_id,name_key),
  FOREIGN KEY (invitation_id) REFERENCES premium_invitations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS premium_media (
  id CHAR(48) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  owner_id INT UNSIGNED NOT NULL,
  mime VARCHAR(100) NOT NULL,
  data LONGBLOB NOT NULL,
  created_at VARCHAR(30) NOT NULL,
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS premium_access (
  token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  invitation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  expires_at BIGINT NOT NULL,
  KEY idx_premium_access_expiry (expires_at),
  FOREIGN KEY (invitation_id) REFERENCES premium_invitations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS premium_support (
  id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  owner_id INT UNSIGNED NOT NULL,
  message TEXT NOT NULL,
  status ENUM('priority-queued','in-progress','resolved') NOT NULL DEFAULT 'priority-queued',
  created_at VARCHAR(30) NOT NULL,
  FOREIGN KEY (owner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS studio_rate_limits (
  `key` CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  count INT UNSIGNED NOT NULL,
  expires_at BIGINT NOT NULL,
  KEY idx_studio_rate_limits_expiry (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
