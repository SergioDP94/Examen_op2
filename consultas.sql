-- Caso 2: consultas de lectura para el dashboard.
-- Los nombres C2_ tienen mayúsculas: conserva las comillas dobles.

-- 1. Leer las dos tablas por separado, si prefieres unirlas con pandas.
SELECT * FROM public."C2_sedes" ORDER BY id_sede;
SELECT * FROM public."C2_operaciones" ORDER BY fecha, id_operacion;

-- 2. Consulta principal: una fila por operación con los datos de la sede.
SELECT
    o.id_operacion, o.fecha, o.id_sede,
    s.nombre_sede, s.zona,
    o.tipo_servicio, o.estado, o.cantidad_paquetes,
    o.tiempo_estimado_horas, o.tiempo_real_horas
FROM public."C2_operaciones" AS o
LEFT JOIN public."C2_sedes" AS s ON o.id_sede = s.id_sede
ORDER BY o.fecha, o.id_operacion;

-- 3. Apoyo: cantidad de operaciones por fecha.
SELECT fecha, COUNT(*) AS operaciones
FROM public."C2_operaciones"
GROUP BY fecha
ORDER BY fecha;

-- 4. Apoyo: cantidad por estado.
SELECT estado, COUNT(*) AS operaciones
FROM public."C2_operaciones"
GROUP BY estado
ORDER BY operaciones DESC;

-- 5. Apoyo: cantidad por sede.
SELECT s.nombre_sede, COUNT(o.id_operacion) AS operaciones
FROM public."C2_sedes" AS s
LEFT JOIN public."C2_operaciones" AS o ON s.id_sede = o.id_sede
GROUP BY s.id_sede, s.nombre_sede
ORDER BY operaciones DESC;

-- Las consultas 3 a 5 resumen la base completa. Para que todos los gráficos
-- respondan a los filtros del dashboard, utiliza la consulta principal y
-- filtra su DataFrame antes de calcular indicadores y agrupaciones.
