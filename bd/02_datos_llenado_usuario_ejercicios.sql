-- =============================================================================
-- 02_datos_llenado_usuario_ejercicios.sql
-- Script idempotente de llenado: crea el usuario (si no existe) y su catálogo
-- unificado de ejercicios (si no existen para ese usuario).
-- Puede ejecutarse N veces sin duplicar registros ni fallar.
-- =============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_gym;

-- -----------------------------------------------------------------------------
-- 1. PARÁMETROS DEL USUARIO (editar si se desea poblar otro usuario)
--    Password por defecto del hash incluido: Admin123 (ajustar si corresponde)
-- -----------------------------------------------------------------------------
SET @USERNAME  = 'admin';
SET @EMAIL     = 'admin@tu-dominio.com';
SET @PASS_HASH = '$2y$10$jWoqzSUbjm6wxiJRm/i4cuOROX1qt2lLnn3PhxveSs/33XFK39yyy';

INSERT INTO users (username, email, password_hash)
SELECT @USERNAME, @EMAIL, @PASS_HASH
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM users
    WHERE username = @USERNAME OR email = @EMAIL
);

SET @USER_ID = (
    SELECT id
    FROM users
    WHERE username = @USERNAME
    LIMIT 1
);

-- -----------------------------------------------------------------------------
-- 2. CATÁLOGO UNIFICADO DE EJERCICIOS (41 ejercicios sin duplicados)
-- -----------------------------------------------------------------------------
INSERT INTO exercises (user_id, name, muscle_group, equipment)
SELECT @USER_ID, src.name, src.muscle_group, src.equipment
FROM (
    -- Movilidad (8)
    SELECT 'Movilidad de tobillo' AS name, 'Movilidad' AS muscle_group, 'Ninguno' AS equipment
    UNION ALL SELECT 'Movilidad de tobillo en posicion de plancha frontal', 'Movilidad', 'Peso corporal'
    UNION ALL SELECT 'Movilidad de tobillo posición abierta', 'Movilidad', 'Peso corporal'
    UNION ALL SELECT 'Rotación tronco en pared', 'Movilidad', 'Pared'
    UNION ALL SELECT 'Push up + caminata lateral desde el suelo', 'Movilidad', 'Peso corporal'
    UNION ALL SELECT 'Dislocaciones de hombro', 'Movilidad', 'Banda / Bastón'
    UNION ALL SELECT 'Caminata Cuadrupedia a sentadilla', 'Movilidad', 'Peso corporal'
    UNION ALL SELECT 'Movilidad de cadera', 'Movilidad', 'Peso corporal'

    -- Zona Media / Core (10)
    UNION ALL SELECT 'Hollow en barra', 'Core', 'Barra de dominadas'
    UNION ALL SELECT 'Plancha Copenhagen', 'Core', 'Banco / Peso corporal'
    UNION ALL SELECT 'Plancha con transferencia', 'Core', 'Mancuerna / Disco'
    UNION ALL SELECT 'Flexiones de tronco talón apoyado', 'Core', 'Mancuerna / Disco'
    UNION ALL SELECT 'Remo 1 brazo en posición de bird dog', 'Core', 'Mancuerna'
    UNION ALL SELECT 'Remo en plancha', 'Core', 'Mancuerna'
    UNION ALL SELECT 'Giros dinámicos con Landmine', 'Core', 'Landmine'
    UNION ALL SELECT 'Rotaciones en polea', 'Core', 'Polea'
    UNION ALL SELECT 'Caminata de granjero unilateral', 'Core', 'Mancuerna / Kettlebell'
    UNION ALL SELECT 'Hiperextensiones en banco', 'Core', 'Banco romano'

    -- Fuerza / Full Body (23)
    UNION ALL SELECT 'Triple extención a una pierna', 'Piernas', 'Peso corporal'
    UNION ALL SELECT 'Triple extención sin salto', 'Piernas', 'Peso corporal'
    UNION ALL SELECT 'Triple extension sin salto con mancuernas', 'Piernas', 'Mancuernas'
    UNION ALL SELECT 'Sentadilla frontal', 'Piernas', 'Barra / Mancuerna'
    UNION ALL SELECT 'Sentadilla isometrica en pared una pierna', 'Piernas', 'Pared'
    UNION ALL SELECT 'Estocada atrás con mancuerna', 'Piernas', 'Mancuernas'
    UNION ALL SELECT 'Subida al banco', 'Piernas', 'Mancuerna / Banco'
    UNION ALL SELECT 'Peso muerto a una pierna', 'Piernas', 'Mancuernas'
    UNION ALL SELECT 'Peso muerto a una pierna con mancuernas', 'Piernas', 'Mancuernas'
    UNION ALL SELECT 'Puente glúteo en cajon una pierna', 'Glúteos', 'Cajón / Mancuerna'
    UNION ALL SELECT 'Floor press alternado', 'Pecho', 'Mancuernas'
    UNION ALL SELECT 'Floor press con mancuernas', 'Pecho', 'Mancuernas'
    UNION ALL SELECT 'Wall push isometrico', 'Pecho / Brazos', 'Pared'
    UNION ALL SELECT 'Remo invertido pies en banco', 'Espalda', 'Peso corporal / Banco'
    UNION ALL SELECT 'Remo invertido supino pies en banco', 'Espalda', 'Peso corporal / Banco'
    UNION ALL SELECT 'Pull-up', 'Espalda', 'Barra de dominadas'
    UNION ALL SELECT 'Pull-up supino', 'Espalda', 'Barra de dominadas'
    UNION ALL SELECT 'Press Landmine', 'Hombros', 'Landmine'
    UNION ALL SELECT 'Press Landmine de pie', 'Hombros', 'Landmine'
    UNION ALL SELECT 'Vuelo posterior', 'Hombros', 'Mancuernas'
    UNION ALL SELECT 'Halo de rodillas alternado', 'Hombros / Core', 'Kettlebell / Disco'
    UNION ALL SELECT 'Fondos', 'Tríceps', 'Paralelas / Peso corporal'
    UNION ALL SELECT 'Snatch al cajon una pierna alternanda', 'Full Body', 'Cajón / Mancuerna'
) AS src
WHERE @USER_ID IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM exercises e
      WHERE e.user_id = @USER_ID
        AND e.name = src.name
  );
