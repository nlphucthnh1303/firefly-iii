-- ==============================================================================
-- FIREFLY III - FULL POSTGRESQL DATABASE INITIALIZATION SCRIPT
-- Generates tables, relationships, constraints, indexes, and seed data.
-- Target DBMS: PostgreSQL 12+
-- Generated on: 2026-08-17 23:17:07
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 0. ENVIRONMENT & SESSION SETTINGS
-- ------------------------------------------------------------------------------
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
-- 1. CLEAN SLATE: DROP EXISTING TABLES IF EXISTS
-- ------------------------------------------------------------------------------
DO $$ DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname = 'public') LOOP
        EXECUTE 'DROP TABLE IF EXISTS ' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END $$;

-- ------------------------------------------------------------------------------
-- 2. TABLE DEFINITIONS & SCHEMA BUILD
-- ------------------------------------------------------------------------------

-- --- Migration: 2016_06_16_000000_create_support_tables.php ---
create table "account_types" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "type" varchar(50) not null);
create table "transaction_currencies" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "code" varchar(3) not null, "name" varchar(255) not null, "symbol" varchar(12) not null);
create table "transaction_types" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "type" varchar(50) not null);
create table "jobs" ("id" bigserial not null primary key, "queue" varchar(191) not null, "payload" text not null, "attempts" smallint not null, "reserved" smallint not null, "reserved_at" integer null, "available_at" integer not null, "created_at" integer not null);
create table "password_resets" ("email" varchar(191) not null, "token" varchar(191) not null, "created_at" timestamp(0) without time zone null);
create table "permissions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "name" varchar(191) not null, "display_name" varchar(191) null, "description" varchar(191) null);
create table "roles" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "name" varchar(191) not null, "display_name" varchar(191) null, "description" varchar(191) null);
create table "permission_role" ("permission_id" integer not null, "role_id" integer not null);
create table "sessions" ("id" varchar(191) not null, "user_id" integer null, "ip_address" varchar(45) null, "user_agent" text null, "payload" text not null, "last_activity" integer not null);
create table "configuration" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "name" varchar(50) not null, "data" text not null);

-- --- Migration: 2016_06_16_000001_create_users_table.php ---
create table "users" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "email" varchar(255) not null, "password" varchar(60) not null, "remember_token" varchar(100) null, "reset" varchar(32) null, "blocked" smallint not null default '0', "blocked_code" varchar(25) null);

-- --- Migration: 2016_06_16_000002_create_main_tables.php ---
create table "accounts" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "account_type_id" integer not null, "name" varchar(1024) not null, "virtual_balance" decimal(32, 12) null, "iban" varchar(255) null, "active" boolean not null default '1', "encrypted" boolean not null default '0');
create table "account_meta" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "account_id" integer not null, "name" varchar(191) not null, "data" text not null);
create table "piggy_banks" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "account_id" integer not null, "name" varchar(1024) not null, "targetamount" decimal(32, 12) not null, "startdate" date null, "targetdate" date null, "order" integer not null default '0', "active" boolean not null default '0', "encrypted" boolean not null default '1');
create table "piggy_bank_repetitions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "piggy_bank_id" integer not null, "startdate" date null, "targetdate" date null, "currentamount" decimal(32, 12) not null);
create table "attachments" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "attachable_id" integer not null, "attachable_type" varchar(255) not null, "md5" varchar(128) not null, "filename" varchar(1024) not null, "title" varchar(1024) null, "description" text null, "notes" text null, "mime" varchar(1024) not null, "size" integer not null, "uploaded" boolean not null default '1');
create table "bills" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "name" varchar(1024) not null, "match" varchar(1024) not null, "amount_min" decimal(32, 12) not null, "amount_max" decimal(32, 12) not null, "date" date not null, "repeat_freq" varchar(30) not null, "skip" smallint not null default '0', "automatch" boolean not null default '1', "active" boolean not null default '1', "name_encrypted" boolean not null default '0', "match_encrypted" boolean not null default '0');
create table "budgets" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "name" varchar(1024) not null, "active" boolean not null default '1', "encrypted" boolean not null default '0');
create table "budget_limits" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "budget_id" integer not null, "startdate" date not null, "amount" decimal(32, 12) not null, "repeat_freq" varchar(30) null, "repeats" boolean not null default '0');
create table "categories" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "name" varchar(1024) not null, "encrypted" boolean not null default '0');
create table "preferences" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "user_id" integer not null, "name" varchar(1024) not null, "data" text not null);
create table "role_user" ("user_id" integer not null, "role_id" integer not null);
create table "rule_groups" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "title" varchar(255) not null, "description" text null, "order" integer not null default '0', "active" boolean not null default '1');
create table "rules" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "rule_group_id" integer not null, "title" varchar(255) not null, "description" text null, "order" integer not null default '0', "active" boolean not null default '1', "stop_processing" boolean not null default '0');
create table "rule_actions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "rule_id" integer not null, "action_type" varchar(50) not null, "action_value" varchar(255) not null, "order" integer not null default '0', "active" boolean not null default '1', "stop_processing" boolean not null default '0');
create table "rule_triggers" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "rule_id" integer not null, "trigger_type" varchar(50) not null, "trigger_value" varchar(255) not null, "order" integer not null default '0', "active" boolean not null default '1', "stop_processing" boolean not null default '0');
create table "tags" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "tag" varchar(1024) not null, "tagMode" varchar(1024) not null, "date" date null, "description" text null, "latitude" decimal(12, 8) null, "longitude" decimal(12, 8) null, "zoomLevel" smallint null);
create table "transaction_journals" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "transaction_type_id" integer not null, "bill_id" integer null, "transaction_currency_id" integer not null, "description" varchar(1024) not null, "date" date not null, "interest_date" date null, "book_date" date null, "process_date" date null, "order" integer not null default '0', "tag_count" integer not null, "encrypted" boolean not null default '1', "completed" boolean not null default '1');
create table "journal_meta" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "transaction_journal_id" integer not null, "name" varchar(255) not null, "data" text not null, "hash" varchar(64) not null);
create table "tag_transaction_journal" ("id" serial not null primary key, "tag_id" integer not null, "transaction_journal_id" integer not null);
create table "budget_transaction_journal" ("id" serial not null primary key, "budget_id" integer not null, "transaction_journal_id" integer not null);
create table "category_transaction_journal" ("id" serial not null primary key, "category_id" integer not null, "transaction_journal_id" integer not null);
create table "piggy_bank_events" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "piggy_bank_id" integer not null, "transaction_journal_id" integer null, "date" date not null, "amount" decimal(32, 12) not null);
create table "transactions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "account_id" integer not null, "transaction_journal_id" integer not null, "description" varchar(1024) null, "amount" decimal(32, 12) not null);
create table "budget_transaction" ("id" serial not null primary key, "budget_id" integer not null, "transaction_id" integer not null);
create table "category_transaction" ("id" serial not null primary key, "category_id" integer not null, "transaction_id" integer not null);

-- --- Migration: 2016_10_22_075804_changes_for_v410.php ---
create table "notes" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "noteable_id" integer not null, "noteable_type" varchar(191) not null, "title" varchar(191) null, "text" text null);

-- --- Migration: 2016_12_22_150431_changes_for_v430.php ---
create table "available_budgets" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "transaction_currency_id" integer not null, "amount" decimal(32, 12) not null, "start_date" date not null, "end_date" date not null);

-- --- Migration: 2017_04_13_163623_changes_for_v440.php ---
create table "currency_exchange_rates" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "from_currency_id" integer not null, "to_currency_id" integer not null, "date" date not null, "rate" decimal(32, 12) not null, "user_rate" decimal(32, 12) null);

-- --- Migration: 2017_08_20_062014_changes_for_v470.php ---
create table "link_types" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "name" varchar(191) not null, "outward" varchar(191) not null, "inward" varchar(191) not null, "editable" boolean not null);
create table "journal_links" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "link_type_id" integer not null, "source_id" integer not null, "destination_id" integer not null, "comment" text null);

-- --- Migration: 2018_01_01_000001_create_oauth_auth_codes_table.php ---
create table "oauth_auth_codes" ("id" varchar(100) not null, "user_id" integer not null, "client_id" integer not null, "scopes" text null, "revoked" boolean not null, "expires_at" timestamp(0) without time zone null);

-- --- Migration: 2018_01_01_000002_create_oauth_access_tokens_table.php ---
create table "oauth_access_tokens" ("id" varchar(100) not null, "user_id" integer null, "client_id" integer not null, "name" varchar(191) null, "scopes" text null, "revoked" boolean not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "expires_at" timestamp(0) without time zone null);

-- --- Migration: 2018_01_01_000003_create_oauth_refresh_tokens_table.php ---
create table "oauth_refresh_tokens" ("id" varchar(100) not null, "access_token_id" varchar(100) not null, "revoked" boolean not null, "expires_at" timestamp(0) without time zone null);

-- --- Migration: 2018_01_01_000004_create_oauth_clients_table.php ---
create table "oauth_clients" ("id" serial not null primary key, "user_id" integer null, "name" varchar(191) not null, "secret" varchar(100) not null, "redirect" text not null, "personal_access_client" boolean not null, "password_client" boolean not null, "revoked" boolean not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null);

-- --- Migration: 2018_01_01_000005_create_oauth_personal_access_clients_table.php ---
create table "oauth_personal_access_clients" ("id" serial not null primary key, "client_id" integer not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null);

-- --- Migration: 2018_06_08_200526_changes_for_v475.php ---
create table "recurrences" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "transaction_type_id" integer not null, "title" varchar(1024) not null, "description" text not null, "first_date" date not null, "repeat_until" date null, "latest_date" date null, "repetitions" smallint not null, "apply_rules" boolean not null default '1', "active" boolean not null default '1');
create table "recurrences_transactions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "recurrence_id" integer not null, "transaction_currency_id" integer not null, "foreign_currency_id" integer null, "source_id" integer not null, "destination_id" integer not null, "amount" decimal(32, 12) not null, "foreign_amount" decimal(32, 12) null, "description" varchar(1024) not null);
create table "recurrences_repetitions" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "recurrence_id" integer not null, "repetition_type" varchar(50) not null, "repetition_moment" varchar(50) not null, "repetition_skip" smallint not null, "weekend" smallint not null);
create table "recurrences_meta" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "recurrence_id" integer not null, "name" varchar(50) not null, "value" text not null);
create table "rt_meta" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "rt_id" integer not null, "name" varchar(50) not null, "value" text not null);

-- --- Migration: 2019_01_28_193833_changes_for_v4710.php ---
create table "transaction_groups" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "title" varchar(1024) null);
create table "group_journals" ("id" serial not null primary key, "transaction_group_id" integer not null, "transaction_journal_id" integer not null);

-- --- Migration: 2019_12_28_191351_make_locations_table.php ---
create table "locations" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "locatable_id" integer not null, "locatable_type" varchar(255) not null, "latitude" decimal(12, 8) null, "longitude" decimal(12, 8) null, "zoom_level" smallint null);

-- --- Migration: 2020_03_13_201950_changes_for_v520.php ---
create table "auto_budgets" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "budget_id" integer not null, "transaction_currency_id" integer not null, "auto_budget_type" smallint not null default '1', "amount" decimal(32, 12) not null, "period" varchar(50) not null);

-- --- Migration: 2020_06_07_063612_changes_for_v530.php ---
create table "object_groups" ("id" serial not null primary key, "user_id" integer not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "title" varchar(255) not null, "order" integer not null default '0');
create table "object_groupables" ("object_group_id" integer not null, "object_groupable_id" integer not null, "object_groupable_type" varchar(255) not null);

-- --- Migration: 2020_11_12_070604_changes_for_v550.php ---
create table "jobs" ("id" bigserial not null primary key, "queue" varchar(191) not null, "payload" text not null, "attempts" smallint not null, "reserved_at" integer null, "available_at" integer not null, "created_at" integer not null);
create table "failed_jobs" ("id" bigserial not null primary key, "uuid" varchar(191) not null, "connection" text not null, "queue" text not null, "payload" text not null, "exception" text not null, "failed_at" timestamp(0) without time zone not null default CURRENT_TIMESTAMP);
create table "webhooks" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "title" varchar(255) not null, "secret" varchar(32) not null, "active" boolean not null default '1', "trigger" smallint not null, "response" smallint not null, "delivery" smallint not null, "url" varchar(1024) not null);
create table "webhook_messages" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "sent" boolean not null default '0', "errored" boolean not null default '0', "webhook_id" integer not null, "uuid" varchar(64) not null, "message" text not null);
create table "webhook_attempts" ("id" serial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "webhook_message_id" integer not null, "status_code" smallint not null default '0', "logs" text null, "response" text null);

-- --- Migration: 2021_08_28_073733_user_groups.php ---
create table "user_groups" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "title" varchar(255) not null);
create table "user_roles" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "title" varchar(255) not null);
create table "group_memberships" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "user_id" integer not null, "user_group_id" bigint not null, "user_role_id" bigint not null);

-- --- Migration: 2021_12_27_000001_create_local_personal_access_tokens_table.php ---
create table "personal_access_tokens" ("id" bigserial not null primary key, "tokenable_type" varchar(191) not null, "tokenable_id" bigint not null, "name" varchar(191) not null, "token" varchar(64) not null, "abilities" text null, "last_used_at" timestamp(0) without time zone null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null);

-- --- Migration: 2022_09_18_123911_create_notifications_table.php ---
create table "notifications" ("id" uuid not null, "type" varchar(191) not null, "notifiable_type" varchar(191) not null, "notifiable_id" bigint not null, "data" text not null, "read_at" timestamp(0) without time zone null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null);

-- --- Migration: 2022_10_01_074908_invited_users.php ---
create table "invited_users" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "user_id" integer not null, "email" varchar(255) not null, "invite_code" varchar(64) not null, "expires" timestamp(0) without time zone not null, "redeemed" boolean not null);

-- --- Migration: 2022_10_01_210238_audit_log_entries.php ---
create table "audit_log_entries" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "deleted_at" timestamp(0) without time zone null, "auditable_id" integer not null, "auditable_type" varchar(191) not null, "changer_id" integer not null, "changer_type" varchar(191) not null, "action" varchar(255) not null, "before" text null, "after" text null);

-- --- Migration: 2023_10_21_113213_add_currency_pivot_tables.php ---
create table "transaction_currency_user" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "user_id" integer not null, "transaction_currency_id" integer not null, "user_default" boolean not null default '0');
create table "transaction_currency_user_group" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "user_group_id" bigint not null, "transaction_currency_id" integer not null, "group_default" boolean not null default '0');

-- --- Migration: 2024_05_12_060551_create_account_balance_table.php ---
create table "account_balances" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "title" varchar(100) null, "account_id" integer not null, "transaction_currency_id" integer not null, "date" date null, "transaction_journal_id" integer null, "balance" decimal(32, 12) not null);

-- --- Migration: 2024_11_30_075826_multi_piggy.php ---
create table "account_piggy_bank" ("id" bigserial not null primary key, "account_id" integer not null, "piggy_bank_id" integer not null, "current_amount" decimal(32, 12) not null default '0');

-- --- Migration: 2025_08_19_180459_create_webhook_details_tables.php ---
create table "webhook_triggers" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "key" smallint not null, "title" varchar(100) not null);
create table "webhook_responses" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "key" smallint not null, "title" varchar(100) not null);
create table "webhook_deliveries" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "key" smallint not null, "title" varchar(100) not null);
create table "webhook_webhook_trigger" ("id" serial not null primary key, "webhook_id" integer not null, "webhook_trigger_id" bigint not null);
create table "webhook_webhook_response" ("id" serial not null primary key, "webhook_id" integer not null, "webhook_response_id" bigint not null);
create table "webhook_webhook_delivery" ("id" serial not null primary key, "webhook_id" integer not null, "webhook_delivery_id" bigint not null);

-- --- Migration: 2025_09_25_175248_create_period_statistics.php ---
create table "period_statistics" ("id" bigserial not null primary key, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "user_group_id" bigint not null, "primary_statable_id" integer null, "primary_statable_type" varchar(255) null, "secondary_statable_id" integer null, "secondary_statable_type" varchar(255) null, "tertiary_statable_id" integer null, "tertiary_statable_type" varchar(255) null, "transaction_currency_id" integer not null, "start" timestamp(0) without time zone null, "start_tz" varchar(50) null, "end" timestamp(0) without time zone null, "end_tz" varchar(50) null, "type" varchar(255) not null, "count" integer not null default '0', "amount" decimal(32, 12) not null);

-- --- Migration: 2026_04_13_185808_migrations_04_2026.php ---
create table "oauth_auth_codes" ("id" char(80) not null, "user_id" bigint not null, "client_id" uuid not null, "scopes" text null, "revoked" boolean not null, "expires_at" timestamp(0) without time zone null);
create table "oauth_access_tokens" ("id" char(80) not null, "user_id" bigint null, "client_id" uuid not null, "name" varchar(191) null, "scopes" text null, "revoked" boolean not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null, "expires_at" timestamp(0) without time zone null);
create table "oauth_refresh_tokens" ("id" char(80) not null, "access_token_id" char(80) not null, "revoked" boolean not null, "expires_at" timestamp(0) without time zone null);
create table "oauth_clients" ("id" uuid not null, "owner_type" varchar(191) null, "owner_id" bigint null, "name" varchar(191) not null, "secret" varchar(191) null, "provider" varchar(191) null, "redirect_uris" text not null, "grant_types" text not null, "revoked" boolean not null, "created_at" timestamp(0) without time zone null, "updated_at" timestamp(0) without time zone null);
create table "oauth_device_codes" ("id" char(80) not null, "user_id" bigint null, "client_id" uuid not null, "user_code" char(8) not null, "scopes" text not null, "revoked" boolean not null, "user_approved_at" timestamp(0) without time zone null, "last_polled_at" timestamp(0) without time zone null, "expires_at" timestamp(0) without time zone null);

-- ------------------------------------------------------------------------------
-- 3. SCHEMA ALTERATIONS & STRUCTURAL MODIFICATIONS
-- ------------------------------------------------------------------------------

-- --- Migration: 2019_02_05_055516_changes_for_v4711.php ---
comment on column "transaction_journals"."date" is NULL;
comment on column "preferences"."data" is NULL;

-- --- Migration: 2019_02_11_170529_changes_for_v4712.php ---
comment on column "transaction_journals"."date" is NULL;

-- --- Migration: 2019_03_22_183214_changes_for_v480.php ---
comment on column "transaction_journals"."transaction_currency_id" is NULL;

-- --- Migration: 2020_07_24_162820_changes_for_v540.php ---
comment on column "oauth_clients"."secret" is NULL;

-- --- Migration: 2020_11_12_070604_changes_for_v550.php ---
drop table if exists "jobs";
drop table if exists "failed_jobs";

-- --- Migration: 2021_05_13_053836_extend_currency_info.php ---
comment on column "transaction_currencies"."code" is NULL;
comment on column "transaction_currencies"."symbol" is NULL;

-- --- Migration: 2021_07_05_193044_drop_tele_table.php ---
drop table if exists "telemetry";

-- --- Migration: 2024_11_30_075826_multi_piggy.php ---
comment on column "piggy_banks"."account_id" is NULL;

-- --- Migration: 2026_04_13_185808_migrations_04_2026.php ---
drop table if exists "oauth_access_tokens";
drop table if exists "oauth_auth_codes";
drop table if exists "oauth_clients";
drop table if exists "oauth_personal_access_clients";
drop table if exists "oauth_refresh_tokens";

-- ------------------------------------------------------------------------------
-- 4. INDEXES & UNIQUE CONSTRAINTS
-- ------------------------------------------------------------------------------

-- --- Migration: 2016_06_16_000000_create_support_tables.php ---
create index "jobs_queue_reserved_reserved_at_index" on "jobs" ("queue", "reserved", "reserved_at");
create index "password_resets_email_index" on "password_resets" ("email");
create index "password_resets_token_index" on "password_resets" ("token");

-- --- Migration: 2018_01_01_000002_create_oauth_access_tokens_table.php ---
create index "oauth_access_tokens_user_id_index" on "oauth_access_tokens" ("user_id");

-- --- Migration: 2018_01_01_000003_create_oauth_refresh_tokens_table.php ---
create index "oauth_refresh_tokens_access_token_id_index" on "oauth_refresh_tokens" ("access_token_id");

-- --- Migration: 2018_01_01_000004_create_oauth_clients_table.php ---
create index "oauth_clients_user_id_index" on "oauth_clients" ("user_id");

-- --- Migration: 2018_01_01_000005_create_oauth_personal_access_clients_table.php ---
create index "oauth_personal_access_clients_client_id_index" on "oauth_personal_access_clients" ("client_id");

-- --- Migration: 2020_11_12_070604_changes_for_v550.php ---
create index "jobs_queue_index" on "jobs" ("queue");
create index "webhooks_title_index" on "webhooks" ("title");
create index "webhooks_secret_index" on "webhooks" ("secret");

-- --- Migration: 2021_12_27_000001_create_local_personal_access_tokens_table.php ---
create index "personal_access_tokens_tokenable_type_tokenable_id_index" on "personal_access_tokens" ("tokenable_type", "tokenable_id");

-- --- Migration: 2022_09_18_123911_create_notifications_table.php ---
create index "notifications_notifiable_type_notifiable_id_index" on "notifications" ("notifiable_type", "notifiable_id");

-- --- Migration: 2024_03_03_174645_add_indices.php ---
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

-- --- Migration: 2026_01_28_201901_migrations_01_2026.php ---
create index "idx_tx_journal_amount" on "transactions" ("transaction_journal_id", "amount");
create index "idx_ttj_journal_tag" on "tag_transaction_journal" ("transaction_journal_id", "tag_id");
create index "idx_tj_deleted" on "transaction_journals" ("deleted_at");

-- --- Migration: 2026_04_13_185808_migrations_04_2026.php ---
create index "oauth_auth_codes_user_id_index" on "oauth_auth_codes" ("user_id");
create index "oauth_access_tokens_user_id_index" on "oauth_access_tokens" ("user_id");
create index "oauth_refresh_tokens_access_token_id_index" on "oauth_refresh_tokens" ("access_token_id");
create index "oauth_clients_owner_type_owner_id_index" on "oauth_clients" ("owner_type", "owner_id");
create index "oauth_device_codes_user_id_index" on "oauth_device_codes" ("user_id");
create index "oauth_device_codes_client_id_index" on "oauth_device_codes" ("client_id");

-- ------------------------------------------------------------------------------
-- 5. FOREIGN KEY CONSTRAINTS & ALTERATIONS
-- ------------------------------------------------------------------------------

-- --- Migration: 2016_06_16_000000_create_support_tables.php ---
alter table "account_types" add constraint "account_types_type_unique" unique ("type");
alter table "transaction_currencies" add constraint "transaction_currencies_code_unique" unique ("code");
alter table "transaction_types" add constraint "transaction_types_type_unique" unique ("type");
alter table "permissions" add constraint "permissions_name_unique" unique ("name");
alter table "roles" add constraint "roles_name_unique" unique ("name");
alter table "permission_role" add constraint "permission_role_permission_id_foreign" foreign key ("permission_id") references "permissions" ("id") on delete cascade on update cascade;
alter table "permission_role" add constraint "permission_role_role_id_foreign" foreign key ("role_id") references "roles" ("id") on delete cascade on update cascade;
alter table "permission_role" add primary key ("permission_id", "role_id");
alter table "sessions" add constraint "sessions_id_unique" unique ("id");

-- --- Migration: 2016_06_16_000002_create_main_tables.php ---
alter table "accounts" add constraint "accounts_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "accounts" add constraint "accounts_account_type_id_foreign" foreign key ("account_type_id") references "account_types" ("id") on delete cascade;
alter table "account_meta" add constraint "account_meta_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "piggy_banks" add constraint "piggy_banks_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "piggy_bank_repetitions" add constraint "piggy_bank_repetitions_piggy_bank_id_foreign" foreign key ("piggy_bank_id") references "piggy_banks" ("id") on delete cascade;
alter table "attachments" add constraint "attachments_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "bills" add constraint "bills_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "budgets" add constraint "budgets_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "budget_limits" add constraint "budget_limits_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;
alter table "categories" add constraint "categories_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "preferences" add constraint "preferences_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "role_user" add constraint "role_user_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade on update cascade;
alter table "role_user" add constraint "role_user_role_id_foreign" foreign key ("role_id") references "roles" ("id") on delete cascade on update cascade;
alter table "role_user" add primary key ("user_id", "role_id");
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
alter table "tag_transaction_journal" add constraint "tag_transaction_journal_tag_id_transaction_journal_id_unique" unique ("tag_id", "transaction_journal_id");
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

-- --- Migration: 2016_10_09_150037_expand_transactions_table.php ---
alter table "transactions" add column "identifier" smallint not null default '0';

-- --- Migration: 2016_11_24_210552_changes_for_v420.php ---
alter table "journal_meta" add column "deleted_at" timestamp(0) without time zone null;

-- --- Migration: 2016_12_22_150431_changes_for_v430.php ---
alter table "available_budgets" add constraint "available_budgets_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "available_budgets" add constraint "available_budgets_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;

-- --- Migration: 2016_12_28_203205_changes_for_v431.php ---
alter table "transaction_currencies" add column "decimal_places" smallint not null default '2';
alter table "budget_limits" rename column "startdate" to "start_date";
alter table "budget_limits" add column "end_date" date null;
alter table "budget_limits" drop column "repeats";
alter table "budget_limits" drop column "repeat_freq";

-- --- Migration: 2017_04_13_163623_changes_for_v440.php ---
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_from_currency_id_foreign" foreign key ("from_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "currency_exchange_rates" add constraint "currency_exchange_rates_to_currency_id_foreign" foreign key ("to_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "transactions" add column "transaction_currency_id" integer null;
alter table "transactions" add constraint "transactions_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;

-- --- Migration: 2017_06_02_105232_changes_for_v450.php ---
alter table "transactions" add column "foreign_amount" decimal(32, 12) null;
alter table "transactions" add column "foreign_currency_id" integer null;
alter table "transactions" add constraint "transactions_foreign_currency_id_foreign" foreign key ("foreign_currency_id") references "transaction_currencies" ("id") on delete set null;

-- --- Migration: 2017_08_20_062014_changes_for_v470.php ---
alter table "link_types" add constraint "link_types_name_outward_inward_unique" unique ("name", "outward", "inward");
alter table "journal_links" add constraint "journal_links_link_type_id_foreign" foreign key ("link_type_id") references "link_types" ("id") on delete cascade;
alter table "journal_links" add constraint "journal_links_source_id_foreign" foreign key ("source_id") references "transaction_journals" ("id") on delete cascade;
alter table "journal_links" add constraint "journal_links_destination_id_foreign" foreign key ("destination_id") references "transaction_journals" ("id") on delete cascade;
alter table "journal_links" add constraint "journal_links_link_type_id_source_id_destination_id_unique" unique ("link_type_id", "source_id", "destination_id");

-- --- Migration: 2017_11_04_170844_changes_for_v470a.php ---
alter table "transactions" add column "reconciled" boolean not null default '0';

-- --- Migration: 2018_01_01_000001_create_oauth_auth_codes_table.php ---
alter table "oauth_auth_codes" add primary key ("id");

-- --- Migration: 2018_01_01_000002_create_oauth_access_tokens_table.php ---
alter table "oauth_access_tokens" add primary key ("id");

-- --- Migration: 2018_01_01_000003_create_oauth_refresh_tokens_table.php ---
alter table "oauth_refresh_tokens" add primary key ("id");

-- --- Migration: 2018_03_19_141348_changes_for_v472.php ---
alter table "attachments" drop column "notes";
alter table "budgets" add column "order" integer not null default '0';

-- --- Migration: 2018_04_07_210913_changes_for_v473.php ---
alter table "bills" add column "transaction_currency_id" integer null;
alter table "bills" add constraint "bills_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;
alter table "rules" add column "strict" boolean not null default '1';

-- --- Migration: 2018_06_08_200526_changes_for_v475.php ---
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

-- --- Migration: 2018_09_05_195147_changes_for_v477.php ---
alter table "budget_limits" add column "transaction_currency_id" integer null;
alter table "budget_limits" add constraint "budget_limits_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete set null;

-- --- Migration: 2018_11_06_172532_changes_for_v479.php ---
alter table "transaction_currencies" add column "enabled" boolean not null default '0';

-- --- Migration: 2019_01_28_193833_changes_for_v4710.php ---
alter table "transaction_groups" add constraint "transaction_groups_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "group_journals" add constraint "group_journals_transaction_group_id_foreign" foreign key ("transaction_group_id") references "transaction_groups" ("id") on delete cascade;
alter table "group_journals" add constraint "group_journals_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "group_journals" add constraint "unique_in_group" unique ("transaction_group_id", "transaction_journal_id");

-- --- Migration: 2019_02_05_055516_changes_for_v4711.php ---
alter table "transaction_journals" alter column "date" type timestamp(0) without time zone, alter column "date" set not null, alter column "date" drop default, alter column "date" drop identity if exists;
alter table "preferences" alter column "data" type text, alter column "data" drop not null, alter column "data" drop default, alter column "data" drop identity if exists;

-- --- Migration: 2019_02_11_170529_changes_for_v4712.php ---
alter table "transaction_journals" alter column "date" type timestamp(0) without time zone, alter column "date" set not null, alter column "date" drop default, alter column "date" drop identity if exists;

-- --- Migration: 2019_03_11_223700_fix_ldap_configuration.php ---
alter table "users" add column "objectguid" uuid null;

-- --- Migration: 2019_03_22_183214_changes_for_v480.php ---
alter table "transaction_journals" alter column "transaction_currency_id" type integer, alter column "transaction_currency_id" drop not null, alter column "transaction_currency_id" drop default, alter column "transaction_currency_id" drop identity if exists;
alter table "transaction_journals" add column "transaction_group_id" integer null;
alter table "transaction_journals" add constraint "transaction_journals_transaction_group_id_foreign" foreign key ("transaction_group_id") references "transaction_groups" ("id") on delete cascade;
alter table "rule_groups" add column "stop_processing" boolean not null default '0';
alter table "users" add column "mfa_secret" varchar(50) null;

-- --- Migration: 2020_03_13_201950_changes_for_v520.php ---
alter table "auto_budgets" add constraint "auto_budgets_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "auto_budgets" add constraint "auto_budgets_budget_id_foreign" foreign key ("budget_id") references "budgets" ("id") on delete cascade;

-- --- Migration: 2020_06_07_063612_changes_for_v530.php ---
alter table "object_groups" add constraint "object_groups_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;

-- --- Migration: 2020_06_30_202620_changes_for_v530a.php ---
alter table "bills" add column "order" integer not null default '0';

-- --- Migration: 2020_07_24_162820_changes_for_v540.php ---
alter table "accounts" add column "order" integer not null default '0';
alter table "oauth_clients" add column "provider" varchar(191) null;
alter table "bills" add column "end_date" date null;
alter table "bills" add column "extension_date" date null;
alter table "oauth_clients" alter column "secret" type varchar(100), alter column "secret" drop not null, alter column "secret" drop default, alter column "secret" drop identity if exists;

-- --- Migration: 2020_11_12_070604_changes_for_v550.php ---
alter table "failed_jobs" add constraint "failed_jobs_uuid_unique" unique ("uuid");
alter table "budget_transaction_journal" add column "budget_limit_id" integer null;
alter table "budget_transaction_journal" add constraint "budget_id_foreign" foreign key ("budget_limit_id") references "budget_limits" ("id") on delete set null;
alter table "budget_limits" add column "period" varchar(12) null;
alter table "budget_limits" add column "generated" boolean not null default '0';
alter table "webhooks" add constraint "webhooks_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "webhook_messages" add constraint "webhook_messages_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_attempts" add constraint "webhook_attempts_webhook_message_id_foreign" foreign key ("webhook_message_id") references "webhook_messages" ("id") on delete cascade;

-- --- Migration: 2021_03_12_061213_changes_for_v550b2.php ---
alter table "recurrences_transactions" add column "transaction_type_id" integer null;
alter table "recurrences_transactions" add constraint "type_foreign" foreign key ("transaction_type_id") references "transaction_types" ("id") on delete set null;

-- --- Migration: 2021_05_09_064644_add_ldap_columns_to_users_table.php ---
alter table "users" add column "domain" varchar(191) null;

-- --- Migration: 2021_05_13_053836_extend_currency_info.php ---
alter table "transaction_currencies" alter column "code" type varchar(51), alter column "code" set not null, alter column "code" drop default, alter column "code" drop identity if exists;
alter table "transaction_currencies" alter column "symbol" type varchar(51), alter column "symbol" set not null, alter column "symbol" drop default, alter column "symbol" drop identity if exists;

-- --- Migration: 2021_08_28_073733_user_groups.php ---
alter table "user_groups" add constraint "user_groups_title_unique" unique ("title");
alter table "user_roles" add constraint "user_roles_title_unique" unique ("title");
alter table "group_memberships" add constraint "group_memberships_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade on update cascade;
alter table "group_memberships" add constraint "group_memberships_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade on update cascade;
alter table "group_memberships" add constraint "group_memberships_user_role_id_foreign" foreign key ("user_role_id") references "user_roles" ("id") on delete cascade on update cascade;
alter table "group_memberships" add constraint "group_memberships_user_id_user_group_id_user_role_id_unique" unique ("user_id", "user_group_id", "user_role_id");
alter table "users" add column "user_group_id" bigint null;
alter table "users" add constraint "type_user_group_id" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "accounts" add column "user_group_id" bigint null;
alter table "accounts" add constraint "accounts_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "attachments" add column "user_group_id" bigint null;
alter table "attachments" add constraint "attachments_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "available_budgets" add column "user_group_id" bigint null;
alter table "available_budgets" add constraint "available_budgets_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "bills" add column "user_group_id" bigint null;
alter table "bills" add constraint "bills_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "budgets" add column "user_group_id" bigint null;
alter table "budgets" add constraint "budgets_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "categories" add column "user_group_id" bigint null;
alter table "categories" add constraint "categories_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "recurrences" add column "user_group_id" bigint null;
alter table "recurrences" add constraint "recurrences_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "object_groups" add column "user_group_id" bigint null;
alter table "object_groups" add constraint "object_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "preferences" add column "user_group_id" bigint null;
alter table "preferences" add constraint "preferences_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "rule_groups" add column "user_group_id" bigint null;
alter table "rule_groups" add constraint "rule_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "rules" add column "user_group_id" bigint null;
alter table "rules" add constraint "rules_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "tags" add column "user_group_id" bigint null;
alter table "tags" add constraint "tags_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "transaction_groups" add column "user_group_id" bigint null;
alter table "transaction_groups" add constraint "transaction_groups_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "transaction_journals" add column "user_group_id" bigint null;
alter table "transaction_journals" add constraint "transaction_journals_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;
alter table "webhooks" add column "user_group_id" bigint null;
alter table "webhooks" add constraint "webhooks_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;

-- --- Migration: 2021_12_27_000001_create_local_personal_access_tokens_table.php ---
alter table "personal_access_tokens" add constraint "personal_access_tokens_token_unique" unique ("token");

-- --- Migration: 2022_08_21_104626_add_user_groups.php ---
alter table "currency_exchange_rates" add column "user_group_id" bigint null;
alter table "currency_exchange_rates" add constraint "cer_to_ugi" foreign key ("user_group_id") references "user_groups" ("id") on delete set null on update cascade;

-- --- Migration: 2022_09_18_123911_create_notifications_table.php ---
alter table "notifications" add primary key ("id");

-- --- Migration: 2022_10_01_074908_invited_users.php ---
alter table "invited_users" add constraint "invited_users_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;

-- --- Migration: 2023_10_21_113213_add_currency_pivot_tables.php ---
alter table "transaction_currency_user" add constraint "transaction_currency_user_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;
alter table "transaction_currency_user" add constraint "transaction_currency_user_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "transaction_currency_user" add constraint "unique_combo" unique ("user_id", "transaction_currency_id");
alter table "transaction_currency_user_group" add constraint "transaction_currency_user_group_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade;
alter table "transaction_currency_user_group" add constraint "transaction_currency_user_group_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "transaction_currency_user_group" add constraint "unique_combo_ug" unique ("user_group_id", "transaction_currency_id");

-- --- Migration: 2024_05_12_060551_create_account_balance_table.php ---
alter table "account_balances" add constraint "account_balances_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "account_balances" add constraint "account_balances_transaction_journal_id_foreign" foreign key ("transaction_journal_id") references "transaction_journals" ("id") on delete cascade;
alter table "account_balances" add constraint "account_balances_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "account_balances" add constraint "unique_account_currency" unique ("account_id", "transaction_currency_id", "transaction_journal_id", "date", "title");

-- --- Migration: 2024_07_28_145631_add_running_balance.php ---
alter table "transactions" add column "balance_before" decimal(32, 12) null;
alter table "transactions" add column "balance_after" decimal(32, 12) null;
alter table "transactions" add column "balance_dirty" boolean not null default '1';

-- --- Migration: 2024_11_05_062108_add_date_tz_columns.php ---
alter table "account_balances" add column "date_tz" varchar(50) null;
alter table "available_budgets" add column "start_date_tz" varchar(50) null;
alter table "available_budgets" add column "end_date_tz" varchar(50) null;
alter table "bills" add column "date_tz" varchar(50) null;
alter table "bills" add column "end_date_tz" varchar(50) null;
alter table "bills" add column "extension_date_tz" varchar(50) null;
alter table "budget_limits" add column "start_date_tz" varchar(50) null;
alter table "budget_limits" add column "end_date_tz" varchar(50) null;
alter table "currency_exchange_rates" add column "date_tz" varchar(50) null;
alter table "invited_users" add column "expires_tz" varchar(50) null;
alter table "piggy_bank_events" add column "date_tz" varchar(50) null;
alter table "piggy_bank_repetitions" add column "startdate_tz" varchar(50) null;
alter table "piggy_bank_repetitions" add column "targetdate_tz" varchar(50) null;
alter table "piggy_banks" add column "startdate_tz" varchar(50) null;
alter table "piggy_banks" add column "targetdate_tz" varchar(50) null;
alter table "recurrences" add column "first_date_tz" varchar(50) null;
alter table "recurrences" add column "repeat_until_tz" varchar(50) null;
alter table "recurrences" add column "latest_date_tz" varchar(50) null;
alter table "tags" add column "date_tz" varchar(50) null;
alter table "transaction_journals" add column "date_tz" varchar(50) null;

-- --- Migration: 2024_11_30_075826_multi_piggy.php ---
alter table "piggy_banks" alter column "account_id" type integer, alter column "account_id" drop not null, alter column "account_id" drop default, alter column "account_id" drop identity if exists;
alter table "piggy_banks" add column "transaction_currency_id" integer null;
alter table "piggy_banks" add constraint "unique_currency" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "piggy_banks" rename column "targetamount" to "target_amount";
alter table "piggy_banks" rename column "startdate" to "start_date";
alter table "piggy_banks" rename column "targetdate" to "target_date";
alter table "piggy_banks" rename column "startdate_tz" to "start_date_tz";
alter table "piggy_banks" rename column "targetdate_tz" to "target_date_tz";
alter table "piggy_banks" add constraint "piggy_banks_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete set null;
alter table "piggy_bank_repetitions" rename column "currentamount" to "current_amount";
alter table "piggy_bank_repetitions" rename column "startdate" to "start_date";
alter table "piggy_bank_repetitions" rename column "targetdate" to "target_date";
alter table "piggy_bank_repetitions" rename column "startdate_tz" to "start_date_tz";
alter table "piggy_bank_repetitions" rename column "targetdate_tz" to "target_date_tz";
alter table "account_piggy_bank" add constraint "account_piggy_bank_account_id_foreign" foreign key ("account_id") references "accounts" ("id") on delete cascade;
alter table "account_piggy_bank" add constraint "account_piggy_bank_piggy_bank_id_foreign" foreign key ("piggy_bank_id") references "piggy_banks" ("id") on delete cascade;
alter table "account_piggy_bank" add constraint "unique_piggy_save" unique ("account_id", "piggy_bank_id");

-- --- Migration: 2024_12_19_061003_add_native_amount_column.php ---
alter table "accounts" add column "native_virtual_balance" decimal(32, 12) null;
alter table "account_piggy_bank" add column "native_current_amount" decimal(32, 12) null;
alter table "auto_budgets" add column "native_amount" decimal(32, 12) null;
alter table "available_budgets" add column "native_amount" decimal(32, 12) null;
alter table "bills" add column "native_amount_min" decimal(32, 12) null;
alter table "bills" add column "native_amount_max" decimal(32, 12) null;
alter table "budget_limits" add column "native_amount" decimal(32, 12) null;
alter table "piggy_bank_events" add column "native_amount" decimal(32, 12) null;
alter table "piggy_banks" add column "native_target_amount" decimal(32, 12) null;
alter table "transactions" add column "native_amount" decimal(32, 12) null;
alter table "transactions" add column "native_foreign_amount" decimal(32, 12) null;

-- --- Migration: 2025_07_10_065736_rename_tag_mode.php ---
alter table "tags" rename column "tagMode" to "tag_mode";

-- --- Migration: 2025_08_19_180459_create_webhook_details_tables.php ---
alter table "webhook_triggers" add constraint "webhook_triggers_key_title_unique" unique ("key", "title");
alter table "webhook_responses" add constraint "webhook_responses_key_title_unique" unique ("key", "title");
alter table "webhook_deliveries" add constraint "webhook_deliveries_key_title_unique" unique ("key", "title");
alter table "webhook_webhook_trigger" add constraint "webhook_webhook_trigger_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_trigger" add constraint "link_to_trigger" foreign key ("webhook_trigger_id") references "webhook_triggers" ("id") on delete cascade;
alter table "webhook_webhook_trigger" add constraint "webhook_webhook_trigger_webhook_id_webhook_trigger_id_unique" unique ("webhook_id", "webhook_trigger_id");
alter table "webhook_webhook_response" add constraint "webhook_webhook_response_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_response" add constraint "link_to_response" foreign key ("webhook_response_id") references "webhook_responses" ("id") on delete cascade;
alter table "webhook_webhook_response" add constraint "webhook_webhook_response_webhook_id_webhook_response_id_unique" unique ("webhook_id", "webhook_response_id");
alter table "webhook_webhook_delivery" add constraint "webhook_webhook_delivery_webhook_id_foreign" foreign key ("webhook_id") references "webhooks" ("id") on delete cascade;
alter table "webhook_webhook_delivery" add constraint "link_to_delivery" foreign key ("webhook_delivery_id") references "webhook_deliveries" ("id") on delete cascade;
alter table "webhook_webhook_delivery" add constraint "webhook_webhook_delivery_webhook_id_webhook_delivery_id_unique" unique ("webhook_id", "webhook_delivery_id");

-- --- Migration: 2025_09_25_175248_create_period_statistics.php ---
alter table "period_statistics" add constraint "period_statistics_transaction_currency_id_foreign" foreign key ("transaction_currency_id") references "transaction_currencies" ("id") on delete cascade;
alter table "period_statistics" add constraint "period_statistics_user_group_id_foreign" foreign key ("user_group_id") references "user_groups" ("id") on delete cascade;

-- --- Migration: 2026_04_13_185808_migrations_04_2026.php ---
alter table "oauth_auth_codes" add primary key ("id");
alter table "oauth_access_tokens" add primary key ("id");
alter table "oauth_refresh_tokens" add primary key ("id");
alter table "oauth_clients" add primary key ("id");
alter table "oauth_device_codes" add primary key ("id");
alter table "oauth_device_codes" add constraint "oauth_device_codes_user_code_unique" unique ("user_code");

-- ------------------------------------------------------------------------------
-- 6. SEED DATA & DEFAULT SYSTEM RECORDS
-- ------------------------------------------------------------------------------

-- ==============================================================================
-- END OF INITIALIZATION SCRIPT
-- ==============================================================================