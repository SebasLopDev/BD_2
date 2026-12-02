CREATE TABLE IF NOT EXISTS public.paciente (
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

CREATE TABLE IF NOT EXISTS public.medico (
    id_medico INT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    estado VARCHAR(15) NOT NULL CHECK (estado IN ('activo', 'inactivo'))
);

CREATE TABLE IF NOT EXISTS public.sala (
    id_sala INT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    tipo VARCHAR(50),
    estado VARCHAR(20) NOT NULL CHECK (
        estado IN ('disponible', 'ocupado', 'no-disponible')
    )
);
