INSERT INTO estudiantes(documento,nombre,apellido,grado) VALUES
('10001','Ana','Pérez',5),('10002','Luis','Gómez',8),('10003','María','López',11)
ON CONFLICT(documento) DO NOTHING;
