-- ============================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS SCALEXTRIC
-- PostgreSQL (VERSIÓN ACTUALIZADA)
-- ============================================

DROP TABLE IF EXISTS logro CASCADE;

DROP TABLE IF EXISTS carrera_campeonato CASCADE;

DROP TABLE IF EXISTS participacion_carrera CASCADE;

DROP TABLE IF EXISTS carrera CASCADE;

DROP TABLE IF EXISTS campeonato CASCADE;

DROP TABLE IF EXISTS circuito CASCADE;

DROP TABLE IF EXISTS coche CASCADE;

DROP TABLE IF EXISTS jugador CASCADE;

DROP TABLE IF EXISTS club CASCADE;

-- ============================================
-- TABLA: CLUB
-- ============================================
CREATE TABLE club (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    logo_url VARCHAR(255),
    configuracion_json JSONB,
    firebase_uid VARCHAR(128) UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE INDEX idx_club_nombre ON club (nombre);

-- ============================================
-- TABLA: JUGADOR
-- ============================================
CREATE TABLE jugador (
    id BIGSERIAL PRIMARY KEY,
    club_id BIGINT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150),
    avatar_url VARCHAR(255),
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    victorias INT DEFAULT 0,
    carreras INT DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_jugador_club FOREIGN KEY (club_id) REFERENCES club (id) ON DELETE CASCADE
);

CREATE INDEX idx_jugador_club_id ON jugador (club_id);

CREATE INDEX idx_jugador_email ON jugador (email);

CREATE UNIQUE INDEX idx_jugador_email_club ON jugador (club_id, email);

COMMENT ON COLUMN jugador.victorias IS 'Total de victorias (posición = 1) - calculado por trigger';

COMMENT ON COLUMN jugador.carreras IS 'Total de carreras finalizadas - calculado por trigger';

-- ============================================
-- TABLA: COCHE
-- ============================================
CREATE TABLE coche (
    id BIGSERIAL PRIMARY KEY,
    club_id BIGINT NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    numero INT,
    color VARCHAR(30),
    caracteristicas JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_coche_club FOREIGN KEY (club_id) REFERENCES club (id) ON DELETE CASCADE
);

CREATE INDEX idx_coche_club_id ON coche (club_id);

CREATE INDEX idx_coche_numero ON coche (numero);

-- ============================================
-- TABLA: CIRCUITO
-- ============================================
CREATE TYPE dificultad_enum AS ENUM ('FACIL', 'MEDIO', 'DIFICIL');

CREATE TABLE circuito (
    id BIGSERIAL PRIMARY KEY,
    club_id BIGINT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    longitud_metros DECIMAL(6, 2),
    num_carriles INT DEFAULT 2,
    dificultad dificultad_enum DEFAULT 'MEDIO',
    imagen_url VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_circuito_club FOREIGN KEY (club_id) REFERENCES club (id) ON DELETE CASCADE,
    CONSTRAINT chk_num_carriles CHECK (
        num_carriles > 0
        AND num_carriles <= 8
    )
);

CREATE INDEX idx_circuito_club_id ON circuito (club_id);

CREATE INDEX idx_circuito_activo ON circuito (activo);

-- ============================================
-- TABLA: CAMPEONATO
-- ============================================
CREATE TYPE estado_campeonato_enum AS ENUM ('PLANIFICADO', 'EN_CURSO', 'FINALIZADO');

CREATE TABLE campeonato (
    id BIGSERIAL PRIMARY KEY,
    club_id BIGINT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    estado estado_campeonato_enum DEFAULT 'PLANIFICADO',
    reglas_puntuacion JSONB,
    total_carreras INT DEFAULT 0,
    total_participantes INT DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_campeonato_club FOREIGN KEY (club_id) REFERENCES club (id) ON DELETE CASCADE,
    CONSTRAINT chk_fechas CHECK (
        fecha_fin IS NULL
        OR fecha_fin >= fecha_inicio
    )
);

CREATE INDEX idx_campeonato_club_id ON campeonato (club_id);

CREATE INDEX idx_campeonato_estado ON campeonato (estado);

CREATE INDEX idx_campeonato_fechas ON campeonato (fecha_inicio, fecha_fin);

COMMENT ON COLUMN campeonato.total_carreras IS 'Total de carreras del campeonato - calculado por trigger';

COMMENT ON COLUMN campeonato.total_participantes IS 'Total de participantes únicos - calculado por trigger';

-- ============================================
-- TABLA: CARRERA
-- ============================================
CREATE TYPE tipo_carrera_enum AS ENUM ('INDIVIDUAL', 'CLASIFICACION', 'FINAL');

CREATE TYPE estado_carrera_enum AS ENUM ('PENDIENTE', 'EN_CURSO', 'FINALIZADA', 'CANCELADA');

CREATE TABLE carrera (
    id BIGSERIAL PRIMARY KEY,
    club_id BIGINT NOT NULL,
    circuito_id BIGINT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    fecha TIMESTAMP NOT NULL,
    tipo tipo_carrera_enum DEFAULT 'INDIVIDUAL',
    estado estado_carrera_enum DEFAULT 'PENDIENTE',
    num_vueltas INT DEFAULT 20,
    observaciones TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_carrera_club FOREIGN KEY (club_id) REFERENCES club (id) ON DELETE CASCADE,
    CONSTRAINT fk_carrera_circuito FOREIGN KEY (circuito_id) REFERENCES circuito (id) ON DELETE RESTRICT,
    CONSTRAINT chk_num_vueltas CHECK (num_vueltas > 0)
);

CREATE INDEX idx_carrera_club_id ON carrera (club_id);

CREATE INDEX idx_carrera_circuito_id ON carrera (circuito_id);

CREATE INDEX idx_carrera_fecha ON carrera (fecha);

CREATE INDEX idx_carrera_estado ON carrera (estado);

-- ============================================
-- TABLA: PARTICIPACION_CARRERA
-- ============================================
CREATE TABLE participacion_carrera (
    id BIGSERIAL PRIMARY KEY,
    carrera_id BIGINT NOT NULL,
    jugador_id BIGINT NOT NULL,
    coche_id BIGINT NOT NULL,
    posicion INT,
    tiempo_total TIME,
    mejor_vuelta TIME,
    vueltas_completadas INT DEFAULT 0,
    descalificado BOOLEAN DEFAULT FALSE,
    notas TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_participacion_carrera FOREIGN KEY (carrera_id) REFERENCES carrera (id) ON DELETE CASCADE,
    CONSTRAINT fk_participacion_jugador FOREIGN KEY (jugador_id) REFERENCES jugador (id) ON DELETE CASCADE,
    CONSTRAINT fk_participacion_coche FOREIGN KEY (coche_id) REFERENCES coche (id) ON DELETE RESTRICT,
    CONSTRAINT chk_posicion CHECK (posicion > 0),
    CONSTRAINT chk_vueltas_completadas CHECK (vueltas_completadas >= 0)
);

CREATE UNIQUE INDEX idx_participacion_carrera_jugador ON participacion_carrera (carrera_id, jugador_id);

CREATE INDEX idx_participacion_carrera_id ON participacion_carrera (carrera_id);

CREATE INDEX idx_participacion_jugador_id ON participacion_carrera (jugador_id);

CREATE INDEX idx_participacion_coche_id ON participacion_carrera (coche_id);

CREATE INDEX idx_participacion_posicion ON participacion_carrera (posicion);

-- ============================================
-- TABLA: CARRERA_CAMPEONATO
-- ============================================
CREATE TABLE carrera_campeonato (
    campeonato_id BIGINT NOT NULL,
    carrera_id BIGINT NOT NULL,
    orden INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (campeonato_id, carrera_id),
    CONSTRAINT fk_carrera_campeonato_campeonato FOREIGN KEY (campeonato_id) REFERENCES campeonato (id) ON DELETE CASCADE,
    CONSTRAINT fk_carrera_campeonato_carrera FOREIGN KEY (carrera_id) REFERENCES carrera (id) ON DELETE CASCADE,
    CONSTRAINT chk_orden CHECK (orden > 0)
);

CREATE UNIQUE INDEX idx_carrera_campeonato_orden ON carrera_campeonato (campeonato_id, orden);

CREATE INDEX idx_carrera_campeonato_campeonato_id ON carrera_campeonato (campeonato_id);

CREATE INDEX idx_carrera_campeonato_carrera_id ON carrera_campeonato (carrera_id);

-- ============================================
-- TABLA: LOGRO
-- ============================================
CREATE TYPE tipo_logro_enum AS ENUM (
    'PRIMERA_VICTORIA',
    'POLE_POSITION',
    'VUELTA_RAPIDA',
    'HAT_TRICK',
    'CAMPEON',
    'RACHA_VICTORIAS',
    'ROOKIE_DEL_AÑO',
    'MASTER_CIRCUITO'
);

CREATE TABLE logro (
    id BIGSERIAL PRIMARY KEY,
    jugador_id BIGINT NOT NULL,
    carrera_id BIGINT,
    tipo_logro tipo_logro_enum NOT NULL,
    titulo VARCHAR(100) NOT NULL,
    descripcion TEXT,
    fecha_obtencion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_logro_jugador FOREIGN KEY (jugador_id) REFERENCES jugador (id) ON DELETE CASCADE,
    CONSTRAINT fk_logro_carrera FOREIGN KEY (carrera_id) REFERENCES carrera (id) ON DELETE SET NULL
);

CREATE INDEX idx_logro_jugador_id ON logro (jugador_id);

CREATE INDEX idx_logro_carrera_id ON logro (carrera_id);

CREATE INDEX idx_logro_tipo ON logro (tipo_logro);

CREATE INDEX idx_logro_fecha ON logro (fecha_obtencion);

-- ============================================
-- TRIGGERS PARA ACTUALIZAR ESTADÍSTICAS
-- ============================================

-- Función para actualizar estadísticas de jugador
CREATE OR REPLACE FUNCTION actualizar_estadisticas_jugador()
RETURNS TRIGGER AS $$
BEGIN
    -- Actualizar victorias y carreras del jugador
    UPDATE jugador
    SET 
        carreras = (
            SELECT COUNT(DISTINCT pc.carrera_id)
            FROM participacion_carrera pc
            JOIN carrera c ON pc.carrera_id = c.id
            WHERE pc.jugador_id = NEW.jugador_id 
            AND c.estado = 'FINALIZADA'
        ),
        victorias = (
            SELECT COUNT(*)
            FROM participacion_carrera pc
            JOIN carrera c ON pc.carrera_id = c.id
            WHERE pc.jugador_id = NEW.jugador_id 
            AND c.estado = 'FINALIZADA'
            AND pc.posicion = 1
        )
    WHERE id = NEW.jugador_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger cuando se actualiza una carrera a FINALIZADA
CREATE TRIGGER trigger_actualizar_estadisticas_jugador
AFTER INSERT OR UPDATE ON participacion_carrera
FOR EACH ROW
EXECUTE FUNCTION actualizar_estadisticas_jugador();

-- Trigger adicional cuando cambia el estado de una carrera
CREATE OR REPLACE FUNCTION actualizar_estadisticas_por_carrera()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo si la carrera se marca como FINALIZADA
    IF NEW.estado = 'FINALIZADA' AND (OLD.estado IS NULL OR OLD.estado != 'FINALIZADA') THEN
        -- Actualizar estadísticas de todos los jugadores de esa carrera
        UPDATE jugador
        SET 
            carreras = (
                SELECT COUNT(DISTINCT pc.carrera_id)
                FROM participacion_carrera pc
                JOIN carrera c ON pc.carrera_id = c.id
                WHERE pc.jugador_id = jugador.id 
                AND c.estado = 'FINALIZADA'
            ),
            victorias = (
                SELECT COUNT(*)
                FROM participacion_carrera pc
                JOIN carrera c ON pc.carrera_id = c.id
                WHERE pc.jugador_id = jugador.id 
                AND c.estado = 'FINALIZADA'
                AND pc.posicion = 1
            )
        WHERE id IN (
            SELECT jugador_id 
            FROM participacion_carrera 
            WHERE carrera_id = NEW.id
        );
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_actualizar_estadisticas_carrera
AFTER UPDATE ON carrera
FOR EACH ROW
EXECUTE FUNCTION actualizar_estadisticas_por_carrera();

-- ============================================
-- TRIGGERS PARA CAMPEONATOS
-- ============================================

-- Función para actualizar estadísticas del campeonato
CREATE OR REPLACE FUNCTION actualizar_estadisticas_campeonato()
RETURNS TRIGGER AS $$
BEGIN
    -- Actualizar total de carreras
    UPDATE campeonato
    SET total_carreras = (
        SELECT COUNT(*)
        FROM carrera_campeonato
        WHERE campeonato_id = COALESCE(NEW.campeonato_id, OLD.campeonato_id)
    )
    WHERE id = COALESCE(NEW.campeonato_id, OLD.campeonato_id);
    
    -- Actualizar total de participantes únicos
    UPDATE campeonato
    SET total_participantes = (
        SELECT COUNT(DISTINCT pc.jugador_id)
        FROM carrera_campeonato cc
        JOIN participacion_carrera pc ON cc.carrera_id = pc.carrera_id
        WHERE cc.campeonato_id = COALESCE(NEW.campeonato_id, OLD.campeonato_id)
    )
    WHERE id = COALESCE(NEW.campeonato_id, OLD.campeonato_id);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger cuando se añade/quita una carrera del campeonato
CREATE TRIGGER trigger_actualizar_campeonato_carreras
AFTER INSERT OR DELETE ON carrera_campeonato
FOR EACH ROW
EXECUTE FUNCTION actualizar_estadisticas_campeonato();

-- Trigger cuando se añade participación a una carrera del campeonato
CREATE OR REPLACE FUNCTION actualizar_participantes_campeonato()
RETURNS TRIGGER AS $$
BEGIN
    -- Actualizar participantes de todos los campeonatos que incluyan esta carrera
    UPDATE campeonato
    SET total_participantes = (
        SELECT COUNT(DISTINCT pc.jugador_id)
        FROM carrera_campeonato cc
        JOIN participacion_carrera pc ON cc.carrera_id = pc.carrera_id
        WHERE cc.campeonato_id = campeonato.id
    )
    WHERE id IN (
        SELECT campeonato_id 
        FROM carrera_campeonato 
        WHERE carrera_id = NEW.carrera_id
    );
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_actualizar_participantes_campeonato
AFTER INSERT OR DELETE ON participacion_carrera
FOR EACH ROW
EXECUTE FUNCTION actualizar_participantes_campeonato();

-- ============================================
-- TRIGGERS PARA UPDATED_AT
-- ============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_club_updated_at BEFORE UPDATE ON club
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_jugador_updated_at BEFORE UPDATE ON jugador
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_coche_updated_at BEFORE UPDATE ON coche
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_circuito_updated_at BEFORE UPDATE ON circuito
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_carrera_updated_at BEFORE UPDATE ON carrera
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_campeonato_updated_at BEFORE UPDATE ON campeonato
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();