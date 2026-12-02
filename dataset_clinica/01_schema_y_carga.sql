-- Generado automáticamente con SEED=20261120
-- Pacientes: 50000, Medicos: 500, Salas: 60, Citas: 1000000

DROP TABLE IF EXISTS Cita;
DROP TABLE IF EXISTS Sala;
DROP TABLE IF EXISTS Medico;
DROP TABLE IF EXISTS Paciente;

CREATE TABLE Paciente (
    id_paciente INT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    dni VARCHAR(15) UNIQUE NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    sexo CHAR(1) NOT NULL CHECK (sexo IN ('M', 'F')),
    telefono VARCHAR(20),
    direccion VARCHAR(200),
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Medico (
    ID_MEDICO INT PRIMARY KEY,
    NOMBRE VARCHAR(50) NOT NULL,
    APELLIDO VARCHAR(50) NOT NULL,
    EMAIL VARCHAR(100) UNIQUE NOT NULL,
    ESTADO VARCHAR(15) NOT NULL CHECK (ESTADO IN ('activo', 'inactivo'))
);

CREATE TABLE Sala (
    ID_SALA INT PRIMARY KEY,
    NOMBRE VARCHAR(50) NOT NULL,
    TIPO VARCHAR(50),
    ESTADO VARCHAR(20) NOT NULL CHECK (ESTADO IN ('disponible', 'ocupado', 'no-disponible'))
);

CREATE TABLE Cita (
    ID_CITA BIGINT PRIMARY KEY,
    FECHA DATE NOT NULL,
    HORA VARCHAR(10) NOT NULL,
    ESTADO VARCHAR(20) NOT NULL CHECK (ESTADO IN ('disponible', 'ocupado', 'no_disponible')),
    MOTIVO VARCHAR(255) NOT NULL,
    ID_MEDICO INT NOT NULL,
    ID_PACIENTE INT NOT NULL,
    ID_SALA INT NOT NULL,
    CONSTRAINT fk_cita_medico FOREIGN KEY (ID_MEDICO) REFERENCES Medico(ID_MEDICO),
    CONSTRAINT fk_cita_paciente FOREIGN KEY (ID_PACIENTE) REFERENCES Paciente(id_paciente),
    CONSTRAINT fk_cita_sala FOREIGN KEY (ID_SALA) REFERENCES Sala(ID_SALA)
);

-- Carga de CSVs (ajustar ruta si se ejecuta desde otro directorio)
\copy paciente FROM 'dataset_clinica/paciente.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\copy medico FROM 'dataset_clinica/medico.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\copy sala FROM 'dataset_clinica/sala.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')

\copy cita FROM 'dataset_clinica/cita.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')