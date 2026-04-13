-- ============================================================
-- BASE DE DATOS: ONG Manos Unidas
-- Motor: MySQL 8.0+
-- Todas las tablas están relacionadas mediante llaves foráneas
-- ============================================================

DROP DATABASE IF EXISTS db_corazones_unidos;
CREATE DATABASE db_corazones_unidos
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE db_corazones_unidos;

-- ============================================================
-- TABLA 1: personas
-- Núcleo central. Cualquier persona que interactúa con la ONG
-- (voluntario, donador, o ambos) vive aquí primero.
-- ============================================================
CREATE TABLE personas (
    id                INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre_completo   VARCHAR(150)    NOT NULL,
    email             VARCHAR(150)    NOT NULL UNIQUE,
    telefono          VARCHAR(20)     NULL,
    ciudad            VARCHAR(100)    NULL,
    direccion         VARCHAR(300)    NULL,
    acepta_privacidad TINYINT(1)      NOT NULL DEFAULT 0,
    recibe_newsletter TINYINT(1)      NOT NULL DEFAULT 0,
    activo            TINYINT(1)      NOT NULL DEFAULT 1,
    fecha_registro    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME      NULL ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_email  (email),
    INDEX idx_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Núcleo central: toda persona que interactúa con la ONG';

-- ============================================================
-- TABLA 2: voluntarios
-- Extiende a personas con datos específicos de voluntariado.
-- Relación: Una persona PUEDE SER voluntario (1 a 1 opcional)
-- ============================================================
CREATE TABLE voluntarios (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_persona      INT UNSIGNED    NOT NULL UNIQUE,
    disponibilidad  ENUM('completa','parcial','fines','eventos') NOT NULL,
    habilidades     TEXT            NULL,
    como_conocio    VARCHAR(500)    NULL,
    estado          ENUM('activo','inactivo','suspendido') NOT NULL DEFAULT 'activo',
    fecha_inicio    DATE            NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_vol_persona FOREIGN KEY (id_persona)
        REFERENCES personas(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Voluntarios: extensión de personas con datos de voluntariado';

-- ============================================================
-- TABLA 3: tipos_donacion
-- Catálogo de artículos que se pueden donar.
-- ============================================================
CREATE TABLE tipos_donacion (
    id           INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    codigo       VARCHAR(30)     NOT NULL UNIQUE,
    nombre       VARCHAR(100)    NOT NULL,
    descripcion  VARCHAR(300)    NULL,
    unidad       VARCHAR(30)     NOT NULL DEFAULT 'unidades',
    es_monetaria TINYINT(1)      NOT NULL DEFAULT 0,
    activo       TINYINT(1)      NOT NULL DEFAULT 1,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Catálogo de tipos de donación aceptados';

INSERT INTO tipos_donacion (codigo, nombre, descripcion, unidad, es_monetaria) VALUES
('alimentos',    'Alimentos no perecederos', 'Arroz, frijoles, pasta, aceite, azúcar, harina, etc.',    'unidades', 0),
('ropa',         'Ropa y calzado',           'Ropa en buen estado para niños y adultos, zapatos, etc.', 'unidades', 0),
('medicamentos', 'Medicamentos',             'Analgésicos, antibióticos, vendas, primeros auxilios.',   'unidades', 0),
('utiles',       'Útiles escolares',         'Cuadernos, lápices, colores, mochilas, etc.',             'unidades', 0),
('juguetes',     'Juguetes',                 'Juguetes educativos, peluches, juegos de mesa.',          'unidades', 0),
('dinero',       'Donación monetaria',       'Cualquier cantidad es bienvenida para apoyar proyectos.','Lempiras',  1);

-- ============================================================
-- TABLA 4: donaciones
-- Cabecera de cada donación. Ligada a la persona que dona.
-- Relación: Una PERSONA puede hacer MUCHAS donaciones (1 a N)
-- ============================================================
CREATE TABLE donaciones (
    id                  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_persona          INT UNSIGNED    NOT NULL,
    estado              ENUM('pendiente','confirmada','recogida','entregada','cancelada')
                                        NOT NULL DEFAULT 'pendiente',
    observaciones       TEXT            NULL,
    fecha_donacion      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME        NULL ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_persona (id_persona),
    INDEX idx_estado  (estado),
    CONSTRAINT fk_don_persona FOREIGN KEY (id_persona)
        REFERENCES personas(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Donaciones: cada donación pertenece a una persona';

-- ============================================================
-- TABLA 5: detalle_donacion
-- Artículos de cada donación.
-- Relación: Una DONACIÓN tiene MUCHOS detalles (1 a N)
-- ============================================================
CREATE TABLE detalle_donacion (
    id               INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_donacion      INT UNSIGNED    NOT NULL,
    id_tipo_donacion INT UNSIGNED    NOT NULL,
    cantidad         DECIMAL(12,2)   NOT NULL DEFAULT 1,
    monto_lempiras   DECIMAL(12,2)   NULL,
    notas            VARCHAR(300)    NULL,
    PRIMARY KEY (id),
    INDEX idx_donacion (id_donacion),
    INDEX idx_tipo     (id_tipo_donacion),
    CONSTRAINT fk_det_donacion FOREIGN KEY (id_donacion)
        REFERENCES donaciones(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_det_tipo FOREIGN KEY (id_tipo_donacion)
        REFERENCES tipos_donacion(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_cantidad CHECK (cantidad > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Detalle de artículos por donación';

-- ============================================================
-- TABLA 6: categorias_actividad
-- Catálogo de categorías para las actividades.
-- ============================================================
CREATE TABLE categorias_actividad (
    id          INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre      VARCHAR(80)     NOT NULL UNIQUE,
    descripcion VARCHAR(200)    NULL,
    icono       VARCHAR(50)     NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Catálogo de categorías de actividades';

INSERT INTO categorias_actividad (nombre, descripcion, icono) VALUES
('Alimentación',  'Programas de desayunos y comedores comunitarios', 'fa-utensils'),
('Educación',     'Alfabetización y talleres vocacionales',          'fa-book'),
('Salud',         'Clínicas móviles y campañas de vacunación',       'fa-medkit'),
('Vivienda',      'Reconstrucción y mejora de hogares',              'fa-home'),
('Agua y saneamiento', 'Pozos y acceso a agua potable',             'fa-tint'),
('Otro',          'Otras actividades de la ONG',                    'fa-hands-helping');

-- ============================================================
-- TABLA 7: actividades
-- Actividades de la ONG.
-- ============================================================
CREATE TABLE actividades (
    id                  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_categoria        INT UNSIGNED    NOT NULL,
    titulo              VARCHAR(200)    NOT NULL,
    descripcion         TEXT            NULL,
    ubicacion           VARCHAR(200)    NULL,
    fecha_actividad     DATETIME        NULL,
    cupo_maximo         INT UNSIGNED    NULL,
    activo              TINYINT(1)      NOT NULL DEFAULT 1,
    fecha_creacion      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_categoria     (id_categoria),
    INDEX idx_fecha         (fecha_actividad),
    CONSTRAINT fk_act_categoria FOREIGN KEY (id_categoria)
        REFERENCES categorias_actividad(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Actividades de la ONG, categorizadas';

-- ============================================================
-- TABLA 8: voluntario_actividad
-- Relación: MUCHOS a MUCHOS entre voluntarios y actividades
-- ============================================================
CREATE TABLE voluntario_actividad (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_voluntario   INT UNSIGNED    NOT NULL,
    id_actividad    INT UNSIGNED    NOT NULL,
    rol             VARCHAR(80)     NULL,
    estado          ENUM('inscrito','confirmado','asistio','no_asistio')
                                    NOT NULL DEFAULT 'inscrito',
    fecha_inscripcion DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_vol_act (id_voluntario, id_actividad),
    INDEX idx_actividad   (id_actividad),
    CONSTRAINT fk_va_voluntario FOREIGN KEY (id_voluntario)
        REFERENCES voluntarios(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_va_actividad FOREIGN KEY (id_actividad)
        REFERENCES actividades(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Participación de voluntarios en actividades';

-- ============================================================
-- TABLA 9: beneficiarios
-- Personas que reciben ayuda de la ONG.
-- ============================================================
CREATE TABLE beneficiarios (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_persona      INT UNSIGNED    NOT NULL UNIQUE,
    tipo_necesidad  SET('alimentacion','educacion','salud','vivienda','agua','otro')
                                    NOT NULL,
    descripcion_caso TEXT           NULL,
    fecha_ingreso   DATE            NOT NULL DEFAULT (CURRENT_DATE),
    activo          TINYINT(1)      NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_ben_persona FOREIGN KEY (id_persona)
        REFERENCES personas(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Beneficiarios: personas que reciben ayuda';

-- ============================================================
-- TABLA 10: beneficiario_actividad
-- Relación: MUCHOS a MUCHOS entre beneficiarios y actividades
-- ============================================================
CREATE TABLE beneficiario_actividad (
    id                INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_beneficiario   INT UNSIGNED    NOT NULL,
    id_actividad      INT UNSIGNED    NOT NULL,
    asistio           TINYINT(1)      NOT NULL DEFAULT 0,
    observaciones     VARCHAR(300)    NULL,
    fecha_registro    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_ben_act (id_beneficiario, id_actividad),
    INDEX idx_actividad (id_actividad),
    CONSTRAINT fk_ba_beneficiario FOREIGN KEY (id_beneficiario)
        REFERENCES beneficiarios(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ba_actividad FOREIGN KEY (id_actividad)
        REFERENCES actividades(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Asistencia de beneficiarios a actividades';

-- ============================================================
-- TABLA 11: suscriptores_newsletter
-- ============================================================
CREATE TABLE suscriptores_newsletter (
    id                INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    email             VARCHAR(150)    NOT NULL UNIQUE,
    id_persona        INT UNSIGNED    NULL,
    activo            TINYINT(1)      NOT NULL DEFAULT 1,
    fecha_suscripcion DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_persona (id_persona),
    CONSTRAINT fk_news_persona FOREIGN KEY (id_persona)
        REFERENCES personas(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suscriptores al newsletter';

-- ============================================================
-- TABLA 12: historial_estados_donacion
-- Auditoría de cambios de estado en donaciones.
-- ============================================================
CREATE TABLE historial_estados_donacion (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_donacion     INT UNSIGNED    NOT NULL,
    estado_anterior VARCHAR(20)     NULL,
    estado_nuevo    VARCHAR(20)     NOT NULL,
    observacion     VARCHAR(300)    NULL,
    fecha_cambio    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_donacion (id_donacion),
    CONSTRAINT fk_hist_donacion FOREIGN KEY (id_donacion)
        REFERENCES donaciones(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Auditoría de cambios de estado';

-- ============================================================
-- TRIGGER: Auditoría automática
-- ============================================================


CREATE TRIGGER trg_auditoria_donacion
AFTER UPDATE ON donaciones
FOR EACH ROW
BEGIN
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO historial_estados_donacion
            (id_donacion, estado_anterior, estado_nuevo)
        VALUES
            (NEW.id, OLD.estado, NEW.estado);
    END IF;
END;

-- ============================================================
-- VISTAS
-- ============================================================

CREATE VIEW vw_donaciones_completas AS
SELECT
    d.id                        AS id_donacion,
    d.estado,
    d.fecha_donacion,
    p.nombre_completo,
    p.email,
    p.telefono,
    p.ciudad,
    p.direccion,
    td.nombre                   AS tipo_donacion,
    td.es_monetaria,
    dd.cantidad,
    dd.monto_lempiras
FROM donaciones d
JOIN personas          p  ON p.id  = d.id_persona
JOIN detalle_donacion  dd ON dd.id_donacion = d.id
JOIN tipos_donacion    td ON td.id = dd.id_tipo_donacion;

CREATE VIEW vw_voluntarios_completos AS
SELECT
    v.id                        AS id_voluntario,
    p.nombre_completo,
    p.email,
    p.telefono,
    p.ciudad,
    v.disponibilidad,
    v.habilidades,
    v.estado,
    v.fecha_inicio,
    COUNT(va.id_actividad)      AS actividades_participadas
FROM voluntarios v
JOIN personas p ON p.id = v.id_persona
LEFT JOIN voluntario_actividad va ON va.id_voluntario = v.id
GROUP BY v.id, p.nombre_completo, p.email, p.telefono,
         p.ciudad, v.disponibilidad, v.habilidades, v.estado, v.fecha_inicio;

CREATE VIEW vw_actividades_completas AS
SELECT
    a.id                        AS id_actividad,
    a.titulo,
    a.descripcion,
    ca.nombre                   AS categoria,
    ca.icono,
    a.ubicacion,
    a.fecha_actividad,
    a.cupo_maximo,
    COUNT(DISTINCT va.id_voluntario)  AS voluntarios_inscritos,
    COUNT(DISTINCT ba.id_beneficiario) AS beneficiarios_registrados
FROM actividades a
JOIN categorias_actividad ca ON ca.id = a.id_categoria
LEFT JOIN voluntario_actividad va ON va.id_actividad = a.id
LEFT JOIN beneficiario_actividad ba ON ba.id_actividad = a.id
WHERE a.activo = 1
GROUP BY a.id, a.titulo, a.descripcion, ca.nombre, ca.icono,
         a.ubicacion, a.fecha_actividad, a.cupo_maximo;

CREATE VIEW vw_estadisticas AS
SELECT
    (SELECT COUNT(*) FROM personas WHERE activo = 1)                        AS total_personas,
    (SELECT COUNT(*) FROM voluntarios WHERE estado = 'activo')              AS total_voluntarios,
    (SELECT COUNT(*) FROM beneficiarios WHERE activo = 1)                   AS total_beneficiarios,
    (SELECT COUNT(*) FROM donaciones)                                       AS total_donaciones,
    (SELECT COUNT(*) FROM donaciones WHERE estado = 'pendiente')           AS donaciones_pendientes,
    (SELECT COALESCE(SUM(dd.monto_lempiras),0)
     FROM detalle_donacion dd
     JOIN tipos_donacion t ON t.id = dd.id_tipo_donacion
     WHERE t.es_monetaria = 1)                                             AS total_lempiras_donados,
    (SELECT COUNT(*) FROM actividades WHERE activo = 1)                     AS actividades_activas,
    (SELECT COUNT(*) FROM suscriptores_newsletter WHERE activo = 1)        AS total_suscriptores;

SELECT 'Base de datos db_manosunidas creada exitosamente.' AS resultado;
