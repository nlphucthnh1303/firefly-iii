-- ==============================================================================
-- FIREFLY III - CONSOLIDATED POSTGRESQL DATABASE INITIALIZATION SCRIPT
-- Consolidated single-pass DDL containing all final tables, schemas, relationships,
-- primary/foreign keys, indexes, and seed data.
-- Target DBMS: PostgreSQL 12+
-- Generated on: 2026-08-17 23:26:06
-- ==============================================================================

SET statement_timeout = 0;
SET lock_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', 'public', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

-- ------------------------------------------------------------------------------
-- DROP EXISTING TABLES (RE-INITIALIZATION CLEAN SLATE)
-- ------------------------------------------------------------------------------
DO $$ DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname = 'public') LOOP
        EXECUTE 'DROP TABLE IF EXISTS ' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END $$;

-- ------------------------------------------------------------------------------
-- 1. CREATE ALL 79 APPLICATION TABLES WITH FINAL COLUMNS
-- ------------------------------------------------------------------------------
CREATE TABLE "account_types" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "type" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_currencies" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "code" varchar(51),
    "name" varchar(255),
    "symbol" varchar(51),
    "decimal_places" smallint DEFAULT 2,
    "enabled" boolean DEFAULT false,
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_types" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "type" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "password_resets" (
    "email" varchar(191),
    "token" varchar(191),
    "created_at" timestamp(0) without time zone
);

CREATE TABLE "permissions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "name" varchar(191),
    "display_name" varchar(191),
    "description" varchar(191),
    PRIMARY KEY ("id")
);

CREATE TABLE "roles" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "name" varchar(191),
    "display_name" varchar(191),
    "description" varchar(191),
    PRIMARY KEY ("id")
);

CREATE TABLE "permission_role" (
    "permission_id" integer,
    "role_id" integer
);

CREATE TABLE "sessions" (
    "id" varchar(191),
    "user_id" integer,
    "ip_address" varchar(45),
    "user_agent" text,
    "payload" text,
    "last_activity" integer
);

CREATE TABLE "configuration" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "name" varchar(50),
    "data" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "users" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "email" varchar(255),
    "password" varchar(60),
    "remember_token" varchar(100),
    "reset" varchar(32),
    "blocked" smallint DEFAULT 0,
    "blocked_code" varchar(25),
    "objectguid" uuid,
    "mfa_secret" varchar(50),
    "domain" varchar(191),
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "accounts" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "account_type_id" integer,
    "name" varchar(1024),
    "virtual_balance" numeric(32, 12),
    "iban" varchar(255),
    "active" boolean DEFAULT true,
    "encrypted" boolean DEFAULT false,
    "order" integer DEFAULT 0,
    "user_group_id" bigint,
    "native_virtual_balance" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "account_meta" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "account_id" integer,
    "name" varchar(191),
    "data" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "piggy_banks" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "account_id" integer,
    "name" varchar(1024),
    "order" integer DEFAULT 0,
    "active" boolean DEFAULT false,
    "encrypted" boolean DEFAULT true,
    "transaction_currency_id" integer,
    "target_amount" numeric(32, 12),
    "start_date" date,
    "target_date" date,
    "start_date_tz" varchar(50),
    "target_date_tz" varchar(50),
    "native_target_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "piggy_bank_repetitions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "piggy_bank_id" integer,
    "current_amount" numeric(32, 12),
    "start_date" date,
    "target_date" date,
    "start_date_tz" varchar(50),
    "target_date_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "attachments" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "attachable_id" integer,
    "attachable_type" varchar(255),
    "md5" varchar(128),
    "filename" varchar(1024),
    "title" varchar(1024),
    "description" text,
    "mime" varchar(1024),
    "size" integer,
    "uploaded" boolean DEFAULT true,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "bills" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "name" varchar(1024),
    "match" varchar(1024),
    "amount_min" numeric(32, 12),
    "amount_max" numeric(32, 12),
    "date" date,
    "repeat_freq" varchar(30),
    "skip" smallint DEFAULT 0,
    "automatch" boolean DEFAULT true,
    "active" boolean DEFAULT true,
    "name_encrypted" boolean DEFAULT false,
    "match_encrypted" boolean DEFAULT false,
    "transaction_currency_id" integer,
    "order" integer DEFAULT 0,
    "end_date" date,
    "extension_date" date,
    "user_group_id" bigint,
    "date_tz" varchar(50),
    "end_date_tz" varchar(50),
    "extension_date_tz" varchar(50),
    "native_amount_min" numeric(32, 12),
    "native_amount_max" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "budgets" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "name" varchar(1024),
    "active" boolean DEFAULT true,
    "encrypted" boolean DEFAULT false,
    "order" integer DEFAULT 0,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "budget_limits" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "budget_id" integer,
    "amount" numeric(32, 12),
    "start_date" date,
    "end_date" date,
    "transaction_currency_id" integer,
    "period" varchar(12),
    "generated" boolean DEFAULT false,
    "start_date_tz" varchar(50),
    "end_date_tz" varchar(50),
    "native_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "categories" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "name" varchar(1024),
    "encrypted" boolean DEFAULT false,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "preferences" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "user_id" integer,
    "name" varchar(1024),
    "data" text,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "role_user" (
    "user_id" integer,
    "role_id" integer
);

CREATE TABLE "rule_groups" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "title" varchar(255),
    "description" text,
    "order" integer DEFAULT 0,
    "active" boolean DEFAULT true,
    "stop_processing" boolean DEFAULT false,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "rules" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "rule_group_id" integer,
    "title" varchar(255),
    "description" text,
    "order" integer DEFAULT 0,
    "active" boolean DEFAULT true,
    "stop_processing" boolean DEFAULT false,
    "strict" boolean DEFAULT true,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "rule_actions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "rule_id" integer,
    "action_type" varchar(50),
    "action_value" varchar(255),
    "order" integer DEFAULT 0,
    "active" boolean DEFAULT true,
    "stop_processing" boolean DEFAULT false,
    PRIMARY KEY ("id")
);

CREATE TABLE "rule_triggers" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "rule_id" integer,
    "trigger_type" varchar(50),
    "trigger_value" varchar(255),
    "order" integer DEFAULT 0,
    "active" boolean DEFAULT true,
    "stop_processing" boolean DEFAULT false,
    PRIMARY KEY ("id")
);

CREATE TABLE "tags" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "tag" varchar(1024),
    "date" date,
    "description" text,
    "latitude" numeric(12, 8),
    "longitude" numeric(12, 8),
    "zoomLevel" smallint,
    "user_group_id" bigint,
    "date_tz" varchar(50),
    "tag_mode" varchar(1024),
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_journals" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "transaction_type_id" integer,
    "bill_id" integer,
    "transaction_currency_id" integer,
    "description" varchar(1024),
    "date" timestamp(0) without time zone,
    "interest_date" date,
    "book_date" date,
    "process_date" date,
    "order" integer DEFAULT 0,
    "tag_count" integer,
    "encrypted" boolean DEFAULT true,
    "completed" boolean DEFAULT true,
    "transaction_group_id" integer,
    "user_group_id" bigint,
    "date_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "journal_meta" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "transaction_journal_id" integer,
    "name" varchar(255),
    "data" text,
    "hash" varchar(64),
    "deleted_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "tag_transaction_journal" (
    "id" bigserial NOT NULL,
    "tag_id" integer,
    "transaction_journal_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "budget_transaction_journal" (
    "id" bigserial NOT NULL,
    "budget_id" integer,
    "transaction_journal_id" integer,
    "budget_limit_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "category_transaction_journal" (
    "id" bigserial NOT NULL,
    "category_id" integer,
    "transaction_journal_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "piggy_bank_events" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "piggy_bank_id" integer,
    "transaction_journal_id" integer,
    "date" date,
    "amount" numeric(32, 12),
    "date_tz" varchar(50),
    "native_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "transactions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "account_id" integer,
    "transaction_journal_id" integer,
    "description" varchar(1024),
    "amount" numeric(32, 12),
    "identifier" smallint DEFAULT 0,
    "transaction_currency_id" integer,
    "foreign_amount" numeric(32, 12),
    "foreign_currency_id" integer,
    "reconciled" boolean DEFAULT false,
    "balance_before" numeric(32, 12),
    "balance_after" numeric(32, 12),
    "balance_dirty" boolean DEFAULT true,
    "native_amount" numeric(32, 12),
    "native_foreign_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "budget_transaction" (
    "id" bigserial NOT NULL,
    "budget_id" integer,
    "transaction_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "category_transaction" (
    "id" bigserial NOT NULL,
    "category_id" integer,
    "transaction_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "notes" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "noteable_id" integer,
    "noteable_type" varchar(191),
    "title" varchar(191),
    "text" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "available_budgets" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "transaction_currency_id" integer,
    "amount" numeric(32, 12),
    "start_date" date,
    "end_date" date,
    "user_group_id" bigint,
    "start_date_tz" varchar(50),
    "end_date_tz" varchar(50),
    "native_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "currency_exchange_rates" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "from_currency_id" integer,
    "to_currency_id" integer,
    "date" date,
    "rate" numeric(32, 12),
    "user_rate" numeric(32, 12),
    "user_group_id" bigint,
    "date_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "link_types" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "name" varchar(191),
    "outward" varchar(191),
    "inward" varchar(191),
    "editable" boolean,
    PRIMARY KEY ("id")
);

CREATE TABLE "journal_links" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "link_type_id" integer,
    "source_id" integer,
    "destination_id" integer,
    "comment" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "recurrences" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "transaction_type_id" integer,
    "title" varchar(1024),
    "description" text,
    "first_date" date,
    "repeat_until" date,
    "latest_date" date,
    "repetitions" smallint,
    "apply_rules" boolean DEFAULT true,
    "active" boolean DEFAULT true,
    "user_group_id" bigint,
    "first_date_tz" varchar(50),
    "repeat_until_tz" varchar(50),
    "latest_date_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "recurrences_transactions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "recurrence_id" integer,
    "transaction_currency_id" integer,
    "foreign_currency_id" integer,
    "source_id" integer,
    "destination_id" integer,
    "amount" numeric(32, 12),
    "foreign_amount" numeric(32, 12),
    "description" varchar(1024),
    "transaction_type_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "recurrences_repetitions" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "recurrence_id" integer,
    "repetition_type" varchar(50),
    "repetition_moment" varchar(50),
    "repetition_skip" smallint,
    "weekend" smallint,
    PRIMARY KEY ("id")
);

CREATE TABLE "recurrences_meta" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "recurrence_id" integer,
    "name" varchar(50),
    "value" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "rt_meta" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "rt_id" integer,
    "name" varchar(50),
    "value" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_groups" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "title" varchar(1024),
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "group_journals" (
    "id" bigserial NOT NULL,
    "transaction_group_id" integer,
    "transaction_journal_id" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "locations" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "locatable_id" integer,
    "locatable_type" varchar(255),
    "latitude" numeric(12, 8),
    "longitude" numeric(12, 8),
    "zoom_level" smallint,
    PRIMARY KEY ("id")
);

CREATE TABLE "auto_budgets" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "budget_id" integer,
    "transaction_currency_id" integer,
    "auto_budget_type" smallint DEFAULT 1,
    "amount" numeric(32, 12),
    "period" varchar(50),
    "native_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "object_groups" (
    "id" bigserial NOT NULL,
    "user_id" integer,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "title" varchar(255),
    "order" integer DEFAULT 0,
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "object_groupables" (
    "object_group_id" integer,
    "object_groupable_id" integer,
    "object_groupable_type" varchar(255)
);

CREATE TABLE "jobs" (
    "id" bigserial NOT NULL,
    "queue" varchar(191),
    "payload" text,
    "attempts" smallint,
    "reserved_at" integer,
    "available_at" integer,
    "created_at" integer,
    PRIMARY KEY ("id")
);

CREATE TABLE "failed_jobs" (
    "id" bigserial NOT NULL,
    "uuid" varchar(191),
    "connection" text,
    "queue" text,
    "payload" text,
    "exception" text,
    "failed_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "webhooks" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "title" varchar(255),
    "secret" varchar(32),
    "active" boolean DEFAULT true,
    "trigger" smallint,
    "response" smallint,
    "delivery" smallint,
    "url" varchar(1024),
    "user_group_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_messages" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "sent" boolean DEFAULT false,
    "errored" boolean DEFAULT false,
    "webhook_id" integer,
    "uuid" varchar(64),
    "message" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_attempts" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "webhook_message_id" integer,
    "status_code" smallint DEFAULT 0,
    "logs" text,
    "response" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "user_groups" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "title" varchar(255),
    PRIMARY KEY ("id")
);

CREATE TABLE "user_roles" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "title" varchar(255),
    PRIMARY KEY ("id")
);

CREATE TABLE "group_memberships" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "user_id" integer,
    "user_group_id" bigint,
    "user_role_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "personal_access_tokens" (
    "id" bigserial NOT NULL,
    "tokenable_type" varchar(191),
    "tokenable_id" bigint,
    "name" varchar(191),
    "token" varchar(64),
    "abilities" text,
    "last_used_at" timestamp(0) without time zone,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "notifications" (
    "id" uuid,
    "type" varchar(191),
    "notifiable_type" varchar(191),
    "notifiable_id" bigint,
    "data" text,
    "read_at" timestamp(0) without time zone,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "invited_users" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "user_id" integer,
    "email" varchar(255),
    "invite_code" varchar(64),
    "expires" timestamp(0) without time zone,
    "redeemed" boolean,
    "expires_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "audit_log_entries" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "deleted_at" timestamp(0) without time zone,
    "auditable_id" integer,
    "auditable_type" varchar(191),
    "changer_id" integer,
    "changer_type" varchar(191),
    "action" varchar(255),
    "before" text,
    "after" text,
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_currency_user" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "user_id" integer,
    "transaction_currency_id" integer,
    "user_default" boolean DEFAULT false,
    PRIMARY KEY ("id")
);

CREATE TABLE "transaction_currency_user_group" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "user_group_id" bigint,
    "transaction_currency_id" integer,
    "group_default" boolean DEFAULT false,
    PRIMARY KEY ("id")
);

CREATE TABLE "account_balances" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "title" varchar(100),
    "account_id" integer,
    "transaction_currency_id" integer,
    "date" date,
    "transaction_journal_id" integer,
    "balance" numeric(32, 12),
    "date_tz" varchar(50),
    PRIMARY KEY ("id")
);

CREATE TABLE "account_piggy_bank" (
    "id" bigserial NOT NULL,
    "account_id" integer,
    "piggy_bank_id" integer,
    "current_amount" numeric(32, 12) DEFAULT 0,
    "native_current_amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_triggers" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "key" smallint,
    "title" varchar(100),
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_responses" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "key" smallint,
    "title" varchar(100),
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_deliveries" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "key" smallint,
    "title" varchar(100),
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_webhook_trigger" (
    "id" bigserial NOT NULL,
    "webhook_id" integer,
    "webhook_trigger_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_webhook_response" (
    "id" bigserial NOT NULL,
    "webhook_id" integer,
    "webhook_response_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "webhook_webhook_delivery" (
    "id" bigserial NOT NULL,
    "webhook_id" integer,
    "webhook_delivery_id" bigint,
    PRIMARY KEY ("id")
);

CREATE TABLE "period_statistics" (
    "id" bigserial NOT NULL,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "user_group_id" bigint,
    "primary_statable_id" integer,
    "primary_statable_type" varchar(255),
    "secondary_statable_id" integer,
    "secondary_statable_type" varchar(255),
    "tertiary_statable_id" integer,
    "tertiary_statable_type" varchar(255),
    "transaction_currency_id" integer,
    "start" timestamp(0) without time zone,
    "start_tz" varchar(50),
    "end" timestamp(0) without time zone,
    "end_tz" varchar(50),
    "type" varchar(255),
    "count" integer DEFAULT 0,
    "amount" numeric(32, 12),
    PRIMARY KEY ("id")
);

CREATE TABLE "oauth_auth_codes" (
    "id" char(80),
    "user_id" bigint,
    "client_id" uuid,
    "scopes" text,
    "revoked" boolean,
    "expires_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "oauth_access_tokens" (
    "id" char(80),
    "user_id" bigint,
    "client_id" uuid,
    "name" varchar(191),
    "scopes" text,
    "revoked" boolean,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    "expires_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "oauth_refresh_tokens" (
    "id" char(80),
    "access_token_id" char(80),
    "revoked" boolean,
    "expires_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "oauth_clients" (
    "id" uuid,
    "owner_type" varchar(191),
    "owner_id" bigint,
    "name" varchar(191),
    "secret" varchar(191),
    "provider" varchar(191),
    "redirect_uris" text,
    "grant_types" text,
    "revoked" boolean,
    "created_at" timestamp(0) without time zone,
    "updated_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

CREATE TABLE "oauth_device_codes" (
    "id" char(80),
    "user_id" bigint,
    "client_id" uuid,
    "user_code" char(8),
    "scopes" text,
    "revoked" boolean,
    "user_approved_at" timestamp(0) without time zone,
    "last_polled_at" timestamp(0) without time zone,
    "expires_at" timestamp(0) without time zone,
    PRIMARY KEY ("id")
);

-- ------------------------------------------------------------------------------
-- 2. UNIQUE CONSTRAINTS
-- ------------------------------------------------------------------------------
alter table "account_types" add constraint "account_types_type_unique" unique ("type");
alter table "transaction_currencies" add constraint "transaction_currencies_code_unique" unique ("code");
alter table "transaction_types" add constraint "transaction_types_type_unique" unique ("type");
alter table "permissions" add constraint "permissions_name_unique" unique ("name");
alter table "roles" add constraint "roles_name_unique" unique ("name");
alter table "sessions" add constraint "sessions_id_unique" unique ("id");
alter table "tag_transaction_journal" add constraint "tag_transaction_journal_tag_id_transaction_journal_id_unique" unique ("tag_id", "transaction_journal_id");
alter table "link_types" add constraint "link_types_name_outward_inward_unique" unique ("name", "outward", "inward");
alter table "journal_links" add constraint "journal_links_link_type_id_source_id_destination_id_unique" unique ("link_type_id", "source_id", "destination_id");
alter table "group_journals" add constraint "unique_in_group" unique ("transaction_group_id", "transaction_journal_id");
alter table "failed_jobs" add constraint "failed_jobs_uuid_unique" unique ("uuid");
alter table "user_groups" add constraint "user_groups_title_unique" unique ("title");
alter table "user_roles" add constraint "user_roles_title_unique" unique ("title");
alter table "group_memberships" add constraint "group_memberships_user_id_user_group_id_user_role_id_unique" unique ("user_id", "user_group_id", "user_role_id");
alter table "personal_access_tokens" add constraint "personal_access_tokens_token_unique" unique ("token");
alter table "transaction_currency_user" add constraint "unique_combo" unique ("user_id", "transaction_currency_id");
alter table "transaction_currency_user_group" add constraint "unique_combo_ug" unique ("user_group_id", "transaction_currency_id");
alter table "account_balances" add constraint "unique_account_currency" unique ("account_id", "transaction_currency_id", "transaction_journal_id", "date", "title");
alter table "account_piggy_bank" add constraint "unique_piggy_save" unique ("account_id", "piggy_bank_id");
alter table "webhook_triggers" add constraint "webhook_triggers_key_title_unique" unique ("key", "title");
alter table "webhook_responses" add constraint "webhook_responses_key_title_unique" unique ("key", "title");
alter table "webhook_deliveries" add constraint "webhook_deliveries_key_title_unique" unique ("key", "title");
alter table "webhook_webhook_trigger" add constraint "webhook_webhook_trigger_webhook_id_webhook_trigger_id_unique" unique ("webhook_id", "webhook_trigger_id");
alter table "webhook_webhook_response" add constraint "webhook_webhook_response_webhook_id_webhook_response_id_unique" unique ("webhook_id", "webhook_response_id");
alter table "webhook_webhook_delivery" add constraint "webhook_webhook_delivery_webhook_id_webhook_delivery_id_unique" unique ("webhook_id", "webhook_delivery_id");
alter table "oauth_device_codes" add constraint "oauth_device_codes_user_code_unique" unique ("user_code");

-- ------------------------------------------------------------------------------
-- 3. INDEXES FOR PERFORMANCE OPTIMIZATION
-- ------------------------------------------------------------------------------
create index "password_resets_email_index" on "password_resets" ("email");
create index "password_resets_token_index" on "password_resets" ("token");
create index "oauth_access_tokens_user_id_index" on "oauth_access_tokens" ("user_id");
create index "oauth_refresh_tokens_access_token_id_index" on "oauth_refresh_tokens" ("access_token_id");
create index "jobs_queue_index" on "jobs" ("queue");
create index "webhooks_title_index" on "webhooks" ("title");
create index "webhooks_secret_index" on "webhooks" ("secret");
create index "personal_access_tokens_tokenable_type_tokenable_id_index" on "personal_access_tokens" ("tokenable_type", "tokenable_id");
create index "notifications_notifiable_type_notifiable_id_index" on "notifications" ("notifiable_type", "notifiable_id");
create index "account_meta_account_id_index" on "account_meta" ("account_id");
create index "accounts_user_id_index" on "accounts" ("user_id");
create index "accounts_user_group_id_index" on "accounts" ("user_group_id");
create index "accounts_account_type_id_index" on "accounts" ("account_type_id");
create index "budgets_user_id_index" on "budgets" ("user_id");
create index "budgets_user_group_id_index" on "budgets" ("user_group_id");
create index "journal_meta_transaction_journal_id_index" on "journal_meta" ("transaction_journal_id");
create index "journal_meta_data_index" on "journal_meta" ("data");
create index "journal_meta_name_index" on "journal_meta" ("name");
create index "category_transaction_journal_transaction_journal_id_index" on "category_transaction_journal" ("transaction_journal_id");
create index "categories_user_id_index" on "categories" ("user_id");
create index "categories_user_group_id_index" on "categories" ("user_group_id");
create index "transaction_groups_user_id_index" on "transaction_groups" ("user_id");
create index "transaction_groups_user_group_id_index" on "transaction_groups" ("user_group_id");
create index "transaction_journals_user_id_index" on "transaction_journals" ("user_id");
create index "transaction_journals_user_group_id_index" on "transaction_journals" ("user_group_id");
create index "transaction_journals_date_index" on "transaction_journals" ("date");
create index "transaction_journals_transaction_group_id_index" on "transaction_journals" ("transaction_group_id");
create index "transaction_journals_transaction_type_id_index" on "transaction_journals" ("transaction_type_id");
create index "transaction_journals_transaction_currency_id_index" on "transaction_journals" ("transaction_currency_id");
create index "transaction_journals_bill_id_index" on "transaction_journals" ("bill_id");
create index "transactions_account_id_index" on "transactions" ("account_id");
create index "transactions_transaction_journal_id_index" on "transactions" ("transaction_journal_id");
create index "transactions_transaction_currency_id_index" on "transactions" ("transaction_currency_id");
create index "transactions_foreign_currency_id_index" on "transactions" ("foreign_currency_id");
create index "idx_tx_journal_amount" on "transactions" ("transaction_journal_id", "amount");
create index "idx_ttj_journal_tag" on "tag_transaction_journal" ("transaction_journal_id", "tag_id");
create index "idx_tj_deleted" on "transaction_journals" ("deleted_at");
create index "oauth_auth_codes_user_id_index" on "oauth_auth_codes" ("user_id");
create index "oauth_clients_owner_type_owner_id_index" on "oauth_clients" ("owner_type", "owner_id");
create index "oauth_device_codes_user_id_index" on "oauth_device_codes" ("user_id");
create index "oauth_device_codes_client_id_index" on "oauth_device_codes" ("client_id");

-- ------------------------------------------------------------------------------
-- 4. FOREIGN KEY CONSTRAINTS & RELATIONSHIPS
-- ------------------------------------------------------------------------------
alter table "permission_role" add constraint "permission_role_permission_id_foreign" foreign key ("permission_id") references "permissions" ("id") on delete cascade on update cascade;
alter table "permission_role" add constraint "permission_role_role_id_foreign" foreign key ("role_id") references "roles" ("id") on delete cascade on update cascade;
alter table "accounts" add constraint "accounts_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "accounts" add constraint "accounts_account_type_id_foreign" foreign key ("account_type_id") references "account_types" ("id") on delete cascade;
alter table "account_meta" add constraint "account_meta_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "piggy_banks" add constraint "piggy_banks_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete set null;
alter table "piggy_bank_repetitions" add constraint "piggy_bank_repetitions_piggy_bank_id_foreign" foreign key ("piggy_bank_id") references "piggy_banks" ("id") on delete cascade;
alter table "attachments" add constraint "attachments_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "bills" add constraint "bills_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "budgets" add constraint "budgets_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "budget_limits" add constraint "budget_limits_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;
alter table "categories" add constraint "categories_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "preferences" add constraint "preferences_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "role_user" add constraint "role_user_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade on update cascade;
alter table "role_user" add constraint "role_user_role_id_foreign" foreign key ("role_id") references "roles" ("id") on delete cascade on update cascade;
alter table "rule_groups" add constraint "rule_groups_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "rules" add constraint "rules_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "rules" add constraint "rules_rule_group_id_foreign" foreign key ("rule_group_id") references "rule_groups" ("id") on delete cascade;
alter table "rule_actions" add constraint "rule_actions_rule_id_foreign" foreign key ("rule_id") references "rules" ("id") on delete cascade;
alter table "rule_triggers" add constraint "rule_triggers_rule_id_foreign" foreign key ("rule_id") references "rules" ("id") on delete cascade;
alter table "tags" add constraint "tags_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "transaction_journals" add constraint "transaction_journals_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "transaction_journals" add constraint "transaction_journals_transaction_type_id_foreign" foreign key ("transaction_type_id") references "transaction_types" ("id") on delete cascade;
alter table "transaction_journals" add constraint "transaction_journals_bill_id_foreign" foreign key ("bill_id") references "bills" ("id") on delete set null;
alter table "transaction_journals" add constraint "transaction_journals_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "journal_meta" add constraint "journal_meta_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "tag_transaction_journal" add constraint "tag_transaction_journal_tag_id_foreign" foreign key ("tag_id") references "tags" ("id") on delete cascade;
alter table "tag_transaction_journal" add constraint "tag_transaction_journal_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "budget_transaction_journal" add constraint "budget_transaction_journal_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;
alter table "budget_transaction_journal" add constraint "budget_transaction_journal_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "category_transaction_journal" add constraint "category_transaction_journal_category_id_foreign" foreign key ("category_id") references "categories" ("id") on delete cascade;
alter table "category_transaction_journal" add constraint "category_transaction_journal_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "piggy_bank_events" add constraint "piggy_bank_events_piggy_bank_id_foreign" foreign key ("piggy_bank_id") references "piggy_banks" ("id") on delete cascade;
alter table "piggy_bank_events" add constraint "piggy_bank_events_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete set null;
alter table "transactions" add constraint "transactions_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "transactions" add constraint "transactions_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "budget_transaction" add constraint "budget_transaction_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;
alter table "budget_transaction" add constraint "budget_transaction_transaction_id_foreign" foreign key ("transaction_id") references "transactions" ("id") on delete cascade;
alter table "category_transaction" add constraint "category_transaction_category_id_foreign" foreign key ("category_id") references "categories" ("id") on delete cascade;
alter table "category_transaction" add constraint "category_transaction_transaction_id_foreign" foreign key ("transaction_id") references "transactions" ("id") on delete cascade;
alter table "available_budgets" add constraint "available_budgets_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "available_budgets" add constraint "available_budgets_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_from_currency_id_foreign" foreign key ("from_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_to_currency_id_foreign" foreign key ("to_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "transactions" add constraint "transactions_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "transactions" add constraint "transactions_foreign_currency_id_foreign" foreign key ("foreign_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "journal_links" add constraint "journal_links_link_type_id_foreign" foreign key ("link_type_id") references "link_types" ("id") on delete cascade;
alter table "journal_links" add constraint "journal_links_source_id_foreign" foreign key ("source_id") references "transaction_journals" ("id") on delete cascade;
alter table "journal_links" add constraint "journal_links_destination_id_foreign" foreign key ("destination_id") references "transaction_journals" ("id") on delete cascade;
alter table "bills" add constraint "bills_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "recurrences" add constraint "recurrences_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "recurrences" add constraint "recurrences_transaction_type_id_foreign" foreign key ("transaction_type_id") references "transaction_types" ("id") on delete cascade;
alter table "recurrences_transactions" add constraint "recurrences_transactions_recurrence_id_foreign" foreign key ("recurrence_id") references "recurrences" ("id") on delete cascade;
alter table "recurrences_transactions" add constraint "recurrences_transactions_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "recurrences_transactions" add constraint "recurrences_transactions_foreign_currency_id_foreign" foreign key ("foreign_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "recurrences_transactions" add constraint "recurrences_transactions_source_id_foreign" foreign key ("source_id") references "accounts" ("id") on delete cascade;
alter table "recurrences_transactions" add constraint "recurrences_transactions_destination_id_foreign" foreign key ("destination_id") references "accounts" ("id") on delete cascade;
alter table "recurrences_repetitions" add constraint "recurrences_repetitions_recurrence_id_foreign" foreign key ("recurrence_id") references "recurrences" ("id") on delete cascade;
alter table "recurrences_meta" add constraint "recurrences_meta_recurrence_id_foreign" foreign key ("recurrence_id") references "recurrences" ("id") on delete cascade;
alter table "rt_meta" add constraint "rt_meta_rt_id_foreign" foreign key ("rt_id") references "recurrences_transactions" ("id") on delete cascade;
alter table "budget_limits" add constraint "budget_limits_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "transaction_groups" add constraint "transaction_groups_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "group_journals" add constraint "group_journals_transaction_group_id_foreign" foreign key ("transaction_group_id") references "transaction_groups" ("id") on delete cascade;
alter table "group_journals" add constraint "group_journals_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "transaction_journals" add constraint "transaction_journals_transaction_group_id_foreign" foreign key ("transaction_group_id") references "transaction_groups" ("id") on delete cascade;
alter table "auto_budgets" add constraint "auto_budgets_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "auto_budgets" add constraint "auto_budgets_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;
alter table "object_groups" add constraint "object_groups_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "budget_transaction_journal" add constraint "budget_id_foreign" foreign key ("budget_limit_id") references "budget_limits" ("id") on delete set null;
alter table "webhooks" add constraint "webhooks_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "webhook_messages" add constraint "webhook_messages_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_attempts" add constraint "webhook_attempts_webhook_message_id_foreign" foreign key ("webhook_message_id") references "webhook_messages" ("id") on delete cascade;
alter table "recurrences_transactions" add constraint "type_foreign" foreign key ("transaction_type_id") references "transaction_types" ("id") on delete set null;
alter table "group_memberships" add constraint "group_memberships_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade on update cascade;
alter table "group_memberships" add constraint "group_memberships_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade on update cascade;
alter table "group_memberships" add constraint "group_memberships_user_role_id_foreign" foreign key ("user_role_id") references "user_roles" ("id") on delete cascade on update cascade;
alter table "users" add constraint "type_user_group_id" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "accounts" add constraint "accounts_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "attachments" add constraint "attachments_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "available_budgets" add constraint "available_budgets_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "bills" add constraint "bills_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "budgets" add constraint "budgets_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "categories" add constraint "categories_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "recurrences" add constraint "recurrences_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "object_groups" add constraint "object_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "preferences" add constraint "preferences_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "rule_groups" add constraint "rule_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "rules" add constraint "rules_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "tags" add constraint "tags_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "transaction_groups" add constraint "transaction_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "transaction_journals" add constraint "transaction_journals_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "webhooks" add constraint "webhooks_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "currency_exchange_rates" add constraint "cer_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "invited_users" add constraint "invited_users_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "transaction_currency_user" add constraint "transaction_currency_user_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "transaction_currency_user" add constraint "transaction_currency_user_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "transaction_currency_user_group" add constraint "transaction_currency_user_group_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade;
alter table "transaction_currency_user_group" add constraint "transaction_currency_user_group_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "account_balances" add constraint "account_balances_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "account_balances" add constraint "account_balances_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "account_balances" add constraint "account_balances_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "piggy_banks" add constraint "unique_currency" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "account_piggy_bank" add constraint "account_piggy_bank_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "account_piggy_bank" add constraint "account_piggy_bank_piggy_bank_id_foreign" foreign key ("piggy_bank_id") references "piggy_banks" ("id") on delete cascade;
alter table "webhook_webhook_trigger" add constraint "webhook_webhook_trigger_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_trigger" add constraint "link_to_trigger" foreign key ("webhook_trigger_id") references "webhook_triggers" ("id") on delete cascade;
alter table "webhook_webhook_response" add constraint "webhook_webhook_response_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_response" add constraint "link_to_response" foreign key ("webhook_response_id") references "webhook_responses" ("id") on delete cascade;
alter table "webhook_webhook_delivery" add constraint "webhook_webhook_delivery_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_delivery" add constraint "link_to_delivery" foreign key ("webhook_delivery_id") references "webhook_deliveries" ("id") on delete cascade;
alter table "period_statistics" add constraint "period_statistics_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "period_statistics" add constraint "period_statistics_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade;

-- ------------------------------------------------------------------------------
-- 5. SEED DATA (DEFAULT SYSTEM REQUISITES)
-- ------------------------------------------------------------------------------

-- ==============================================================================
-- END OF CONSOLIDATED INITIALIZATION SCRIPT
-- ==============================================================================