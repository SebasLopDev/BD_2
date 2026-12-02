CREATE SCHEMA IF NOT EXISTS range_dist;
CREATE SCHEMA IF NOT EXISTS hash_dist;

CREATE TABLE IF NOT EXISTS range_dist.cita (
    id_cita BIGINT PRIMARY KEY,
    fecha DATE NOT NULL,
    hora VARCHAR(10) NOT NULL,
    estado VARCHAR(20) NOT NULL
        CHECK (estado IN ('disponible', 'ocupado', 'no_disponible')),
    motivo VARCHAR(255) NOT NULL,
    id_medico INT NOT NULL,
    id_paciente INT NOT NULL,
    id_sala INT NOT NULL,

    CONSTRAINT fk_range_medico
        FOREIGN KEY (id_medico) REFERENCES public.medico(id_medico),
    CONSTRAINT fk_range_paciente
        FOREIGN KEY (id_paciente) REFERENCES public.paciente(id_paciente),
    CONSTRAINT fk_range_sala
        FOREIGN KEY (id_sala) REFERENCES public.sala(id_sala)
);

CREATE TABLE IF NOT EXISTS hash_dist.cita (
    id_cita BIGINT PRIMARY KEY,
    fecha DATE NOT NULL,
    hora VARCHAR(10) NOT NULL,
    estado VARCHAR(20) NOT NULL
        CHECK (estado IN ('disponible', 'ocupado', 'no_disponible')),
    motivo VARCHAR(255) NOT NULL,
    id_medico INT NOT NULL,
    id_paciente INT NOT NULL,
    id_sala INT NOT NULL,

    CONSTRAINT fk_hash_medico
        FOREIGN KEY (id_medico) REFERENCES public.medico(id_medico),
    CONSTRAINT fk_hash_paciente
        FOREIGN KEY (id_paciente) REFERENCES public.paciente(id_paciente),
    CONSTRAINT fk_hash_sala
        FOREIGN KEY (id_sala) REFERENCES public.sala(id_sala)
);
