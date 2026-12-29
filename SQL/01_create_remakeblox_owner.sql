-- RemakeBlox - primeiro usuario (dono/administrador)
-- Execute com psql depois de aplicar api/sql/schema.sql.
--
-- IMPORTANTE:
-- A aplicacao usa Argon2 via Sodium (Roblox.Libraries.Password.PasswordHasher).
-- Gere um hash Argon2 valido com o proprio PasswordHasher e cole quando solicitado.
-- Nao coloque a senha em texto puro neste arquivo.
--
-- O ID 1 deve corresponder a OwnerUserId = "1" em Roblox.Website/appsettings.json.

\prompt 'Cole o hash Argon2 da senha do usuario REMAKEBLOX: ' password_hash

BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."user" WHERE id = 1 OR lower(username) = lower('REMAKEBLOX')) THEN
        RAISE EXCEPTION 'Ja existe um usuario com ID 1 ou username REMAKEBLOX. Nenhuma alteracao foi feita.';
    END IF;
END
$$;

INSERT INTO public."user"
    (id, username, password, status, created_at, description, online_at,
     session_key, is_18_plus, session_expired_at, verified)
VALUES
    (1, 'REMAKEBLOX', :'password_hash', 1, CURRENT_TIMESTAMP,
     'Official RemakeBlox account', CURRENT_TIMESTAMP, 0, false, NULL, true);

-- Configuracoes iniciais da conta.
INSERT INTO public.user_settings
    (user_id, inventory_privacy, theme, gender, trade_privacy,
     trade_filter, private_message_privacy, "2020_menu_enabled")
VALUES
    (1, 1, 1, 3, 1, 1, 1, 1);

-- Saldo inicial padrao do cadastro do projeto.
INSERT INTO public.user_economy (user_id, balance_robux, balance_tickets)
VALUES (1, 100, 0);

-- Avatar padrao (R6/classico).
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

-- Sincroniza a sequencia de IDs caso a coluna use SERIAL.
SELECT setval(
    pg_get_serial_sequence('public."user"', 'id'),
    GREATEST((SELECT COALESCE(MAX(id), 1) FROM public."user"), 1),
    true
)
WHERE pg_get_serial_sequence('public."user"', 'id') IS NOT NULL;

COMMIT;

-- O dono e reconhecido pelo OwnerUserId configurado como "1".
-- Nao e necessario adicionar permissoes em user_permission para o owner.
