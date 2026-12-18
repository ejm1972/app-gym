-- =============================================================================
-- 04_datos_llenado_rutina_202608.sql
-- Script idempotente para cargar la rutina "Rutina Pre-Operatoria 202608" al
-- usuario indicado en @USERNAME.
-- Requiere haber ejecutado previamente 02_datos_llenado_usuario_ejercicios.sql.
-- Puede ejecutarse N veces sin duplicar registros ni alterar datos existentes.
-- =============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_gym;

SET @USERNAME     = 'admin';
SET @ROUTINE_NAME = 'Rutina Pre-Operatoria 202608';
SET @ROUTINE_DESC = 'Programa de acondicionamiento pre-operatorio estructurado en bloques de Movilidad, Zona Media y Fuerza.';

SET @USER_ID = (SELECT id FROM users WHERE username = @USERNAME LIMIT 1);

-- -----------------------------------------------------------------------------
-- 1. RUTINA
-- -----------------------------------------------------------------------------
INSERT INTO routines (user_id, name, description)
SELECT @USER_ID, @ROUTINE_NAME, @ROUTINE_DESC
FROM DUAL
WHERE @USER_ID IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM routines r
      WHERE r.user_id = @USER_ID AND r.name = @ROUTINE_NAME
  );

SET @ROUTINE_ID = (
    SELECT id FROM routines
    WHERE user_id = @USER_ID AND name = @ROUTINE_NAME
    ORDER BY id ASC LIMIT 1
);

-- -----------------------------------------------------------------------------
-- 2. DÍAS
-- -----------------------------------------------------------------------------
INSERT INTO routine_days (routine_id, name, order_index)
SELECT @ROUTINE_ID, d.name, d.order_index
FROM (
    SELECT 'Día 1' AS name, 1 AS order_index
    UNION ALL
    SELECT 'Día 2', 2
) AS d
WHERE @ROUTINE_ID IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM routine_days rd
      WHERE rd.routine_id = @ROUTINE_ID AND rd.name = d.name
  );

SET @DAY1_ID = (SELECT id FROM routine_days WHERE routine_id = @ROUTINE_ID AND name = 'Día 1' ORDER BY id ASC LIMIT 1);
SET @DAY2_ID = (SELECT id FROM routine_days WHERE routine_id = @ROUTINE_ID AND name = 'Día 2' ORDER BY id ASC LIMIT 1);

-- =============================================================================
-- DÍA 1
-- =============================================================================

-- DÍA 1 / Bloque 1: Movilidad
INSERT INTO routine_blocks (routine_day_id, name, block_type, order_index)
SELECT @DAY1_ID, 'Bloque Movilidad', 'TRADITIONAL', 1
FROM DUAL
WHERE @DAY1_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Movilidad');
SET @D1_B1_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Movilidad' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D1_B1_ID, e.id, 2, 10, 10, 'A1', 1 FROM exercises e
WHERE @D1_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Movilidad de tobillo en posicion de plancha frontal'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B1_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D1_B1_ID, e.id, 2, 10, 10, 'A2', 2 FROM exercises e
WHERE @D1_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Rotación tronco en pared'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B1_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D1_B1_ID, e.id, 2, 10, 10, 'A3', 3 FROM exercises e
WHERE @D1_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Caminata Cuadrupedia a sentadilla'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B1_ID AND re.exercise_id = e.id AND re.order_index = 3);

-- DÍA 1 / Bloque 2: Zona Media (Circuito de Tiempo: 20s trabajo x 40s descanso)
INSERT INTO routine_blocks (routine_day_id, name, block_type, work_seconds, rest_between_exercises, order_index)
SELECT @DAY1_ID, 'Bloque Zona Media', 'CIRCUIT', 20, 40, 2
FROM DUAL
WHERE @DAY1_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Zona Media');
SET @D1_B2_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Zona Media' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, subgroup_label, notes, order_index)
SELECT @D1_B2_ID, e.id, 3, 20, 40, 'A1', 'trabajo+descanso 20+40', 1 FROM exercises e
WHERE @D1_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Hollow en barra'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B2_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, subgroup_label, notes, order_index)
SELECT @D1_B2_ID, e.id, 3, 20, 40, 'A2', 'trabajo+descanso 20+40', 2 FROM exercises e
WHERE @D1_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Plancha Copenhagen'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B2_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, target_weight, subgroup_label, notes, order_index)
SELECT @D1_B2_ID, e.id, 3, 20, 40, 2.50, 'A3', 'trabajo+descanso 20+40', 3 FROM exercises e
WHERE @D1_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Flexiones de tronco talón apoyado'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B2_ID AND re.exercise_id = e.id AND re.order_index = 3);

-- DÍA 1 / Bloque 3: Fuerza
INSERT INTO routine_blocks (routine_day_id, name, block_type, order_index)
SELECT @DAY1_ID, 'Bloque Fuerza', 'TRADITIONAL', 3
FROM DUAL
WHERE @DAY1_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Fuerza');
SET @D1_B3_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY1_ID AND name = 'Bloque Fuerza' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D1_B3_ID, e.id, 3, 6, 6, 12.50, 'A1', 1 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Triple extension sin salto con mancuernas'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, notes, order_index)
SELECT @D1_B3_ID, e.id, 3, 3, 3, 'B1', 'repes de 8"', 2 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Wall push isometrico'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D1_B3_ID, e.id, 3, 8, 8, 25.00, 'B2', 3 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Estocada atrás con mancuerna'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 3);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D1_B3_ID, e.id, 3, 8, 8, 25.00, 'C1', 4 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Floor press con mancuernas'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 4);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D1_B3_ID, e.id, 3, 8, 8, 25.00, 'D1', 5 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Peso muerto a una pierna con mancuernas'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 5);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D1_B3_ID, e.id, 3, 10, 10, 40.00, 'D2', 6 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Press Landmine de pie'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 6);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, notes, order_index)
SELECT @D1_B3_ID, e.id, 3, 12, 12, 10.00, 'E1', '2 repes de 5"+10', 7 FROM exercises e
WHERE @D1_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Fondos'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D1_B3_ID AND re.exercise_id = e.id AND re.order_index = 7);

-- =============================================================================
-- DÍA 2
-- =============================================================================

-- DÍA 2 / Bloque 1: Movilidad
INSERT INTO routine_blocks (routine_day_id, name, block_type, order_index)
SELECT @DAY2_ID, 'Bloque Movilidad', 'TRADITIONAL', 1
FROM DUAL
WHERE @DAY2_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Movilidad');
SET @D2_B1_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Movilidad' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D2_B1_ID, e.id, 2, 10, 10, 'A1', 1 FROM exercises e
WHERE @D2_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Dislocaciones de hombro'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B1_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D2_B1_ID, e.id, 2, 10, 10, 'A2', 2 FROM exercises e
WHERE @D2_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Movilidad de tobillo posición abierta'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B1_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, order_index)
SELECT @D2_B1_ID, e.id, 2, 10, 10, 'A3', 3 FROM exercises e
WHERE @D2_B1_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Movilidad de cadera'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B1_ID AND re.exercise_id = e.id AND re.order_index = 3);

-- DÍA 2 / Bloque 2: Zona Media (Circuito de Tiempo)
INSERT INTO routine_blocks (routine_day_id, name, block_type, work_seconds, rest_between_exercises, order_index)
SELECT @DAY2_ID, 'Bloque Zona Media', 'CIRCUIT', 20, 40, 2
FROM DUAL
WHERE @DAY2_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Zona Media');
SET @D2_B2_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Zona Media' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, subgroup_label, notes, order_index)
SELECT @D2_B2_ID, e.id, 3, 20, 40, 'A1', 'trabajo+descanso 20+40', 1 FROM exercises e
WHERE @D2_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Remo en plancha'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B2_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, subgroup_label, notes, order_index)
SELECT @D2_B2_ID, e.id, 3, 20, 40, 'A2', 'trabajo+descanso 20+40', 2 FROM exercises e
WHERE @D2_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Rotaciones en polea'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B2_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, work_seconds, rest_seconds, subgroup_label, notes, order_index)
SELECT @D2_B2_ID, e.id, 3, 20, 40, 'A3', 'trabajo+descanso 20+40', 3 FROM exercises e
WHERE @D2_B2_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Hiperextensiones en banco'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B2_ID AND re.exercise_id = e.id AND re.order_index = 3);

-- DÍA 2 / Bloque 3: Fuerza
INSERT INTO routine_blocks (routine_day_id, name, block_type, order_index)
SELECT @DAY2_ID, 'Bloque Fuerza', 'TRADITIONAL', 3
FROM DUAL
WHERE @DAY2_ID IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Fuerza');
SET @D2_B3_ID = (SELECT id FROM routine_blocks WHERE routine_day_id = @DAY2_ID AND name = 'Bloque Fuerza' ORDER BY id ASC LIMIT 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D2_B3_ID, e.id, 3, 4, 4, 20.00, 'A1', 1 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Snatch al cajon una pierna alternanda'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 1);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, notes, order_index)
SELECT @D2_B3_ID, e.id, 3, 2, 2, 'B1', 'repes de 10"', 2 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Sentadilla isometrica en pared una pierna'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 2);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, subgroup_label, notes, order_index)
SELECT @D2_B3_ID, e.id, 3, 11, 11, 'B2', '1 repes de 5"+10', 3 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Remo invertido supino pies en banco'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 3);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D2_B3_ID, e.id, 3, 8, 8, 55.00, 'C1', 4 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Sentadilla frontal'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 4);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D2_B3_ID, e.id, 3, 13, 13, 27.50, 'D1', 5 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Puente glúteo en cajon una pierna'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 5);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D2_B3_ID, e.id, 3, 8, 8, 15.00, 'D2', 6 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Halo de rodillas alternado'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 6);

INSERT INTO routine_exercises (routine_block_id, exercise_id, sets, target_reps_min, target_reps_max, target_weight, subgroup_label, order_index)
SELECT @D2_B3_ID, e.id, 3, 6, 6, 5.00, 'E1', 7 FROM exercises e
WHERE @D2_B3_ID IS NOT NULL AND e.user_id = @USER_ID AND e.name = 'Pull-up'
  AND NOT EXISTS (SELECT 1 FROM routine_exercises re WHERE re.routine_block_id = @D2_B3_ID AND re.exercise_id = e.id AND re.order_index = 7);
