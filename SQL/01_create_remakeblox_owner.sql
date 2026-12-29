-- RemakeBlox - first user (owner/administrator)
-- Run with psql after applying api/sql/schema.sql.
--
-- IMPORTANT:
-- The application uses Argon2 through Sodium
-- (Roblox.Libraries.Password.PasswordHasher).
-- Generate a valid Argon2 hash with the application's PasswordHasher
-- and paste it when prompted. Never store a plaintext password here.
--
-- User ID 1 must match OwnerUserId = "1" in
-- Roblox.Website/appsettings.json.

\prompt 'Enter the Argon2 password hash for user REMAKEBLOX: ' password_hash

BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."user" WHERE id = 1 OR lower(username) = lower('REMAKEBLOX')) THEN
        RAISE EXCEPTION 'A user with ID 1 or username REMAKEBLOX already exists. No changes were made.';
    END IF;
END
$$;

INSERT INTO public."user"
    (id, username, password, status, created_at, description, online_at,
     session_key, is_18_plus, session_expired_at, verified)
VALUES
    (1, 'REMAKEBLOX', :'password_hash', 1, CURRENT_TIMESTAMP,
     'Official RemakeBlox account', CURRENT_TIMESTAMP, 0, false, NULL, true);

-- Initial account settings.
INSERT INTO public.user_settings
    (user_id, inventory_privacy, theme, gender, trade_privacy,
     trade_filter, private_message_privacy, "2020_menu_enabled")
VALUES
    (1, 1, 1, 3, 1, 1, 1, 1);

-- Default signup balance.
INSERT INTO public.user_economy (user_id, balance_robux, balance_tickets)
VALUES (1, 100, 0);

-- Default classic (R6) avatar.
INSERT INTO public.user_avatar
    (user_id, thumbnail_url, avatar_type, scale_height, scale_width,
     scale_head, scale_depth, scale_proportion, scale_body_type,
     head_color_id, torso_color_id, right_arm_color_id, left_arm_color_id,
     right_leg_color_id, left_leg_color_id, headshot_thumbnail_url)
VALUES
    (1, '/images/thumbnails/default_thumbnail.png', 2, 1, 1, 1, 1, 0, 0,
     194, 23, 194, 194, 102, 102,
     '/images/thumbnails/default_headshot.png');

INSERT INTO public.user_avatar_type
    (user_id, r15, height, width, head, proportion, body_type)
VALUES
    (1, false, 100, 100, 100, 0, 0);

-- Synchronize the ID sequence if the column uses SERIAL.
SELECT setval(
    pg_get_serial_sequence('public."user"', 'id'),
    GREATEST((SELECT COALESCE(MAX(id), 1) FROM public."user"), 1),
    true
)
WHERE pg_get_serial_sequence('public."user"', 'id') IS NOT NULL;

COMMIT;

-- The owner is recognized through OwnerUserId set to "1".
-- No user_permission entries are required for the owner account.
