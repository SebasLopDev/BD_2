-- Carga inicial de las tablas de referencia en nodo_a.
-- Las tablas se replicarán posteriormente hacia nodo_b y nodo_c.

\copy public.paciente (id_paciente, nombre, apellido, dni, fecha_nacimiento, sexo, telefono, direccion, email) FROM '/tmp/paciente.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

\copy public.medico (id_medico, nombre, apellido, email, estado) FROM '/tmp/medico.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

\copy public.sala (id_sala, nombre, tipo, estado) FROM '/tmp/sala.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');
