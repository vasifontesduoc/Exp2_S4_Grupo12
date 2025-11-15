-- SOLUCIONES A LOS CASOS
-- Experiencia 2 semana 4 JOINS
-- Valeria Sifontes y Bastián Valdivia grupo 12

-- CASO 1
-- LISTA DE TRABAJADORES

SELECT
    INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS nombre_completo,
    t.numrut || '-' || t.dvrut AS rut_completo,
    INITCAP(tt.desc_categoria) AS categoria,
    INITCAP(c.nombre_ciudad) AS ciudad,
    TO_CHAR(t.sueldo_base, '$999G999G999') AS sueldo_base,
    TO_CHAR(t.fecing, 'DD/MM/YYYY') AS fecha_ingr
FROM trabajador t
JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY
    c.nombre_ciudad DESC,
    t.sueldo_base ASC;

-- CASO 2
-- LISTA DE CAJEROS

SELECT
    t.numrut || '-' || t.dvrut AS rut_completo,
    INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS nombre_completo,
    COUNT(tc.nro_ticket) AS cant_tickets,
    TO_CHAR(SUM(tc.monto_ticket), '$999G999G999') AS total_vendido,
    TO_CHAR(SUM(ct.valor_comision), '$999G999G999') AS total_comision,
    INITCAP(c.nombre_ciudad) AS ciudad
FROM trabajador t
JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
JOIN tickets_concierto tc ON t.numrut = tc.numrut_t
JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad
WHERE UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY
    t.nombre, t.appaterno, t.apmaterno,
    t.numrut, t.dvrut, c.nombre_ciudad
HAVING SUM(tc.monto_ticket) > 50000
ORDER BY SUM(tc.monto_ticket) DESC;


-- CASO 3
-- LISTA DE BONIFICACIONES

SELECT
    t.numrut || '-' || t.dvrut AS rut,
    INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS nombre_completo,
    EXTRACT(YEAR FROM t.fecing) AS anno_ingreso,
    (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) AS antiguedad,
    NVL((SELECT COUNT(*) 
         FROM asignacion_familiar af 
         WHERE af.numrut_t = t.numrut), 0) AS cargas_fam,
    INITCAP(i.nombre_isapre) AS isapre,
    TO_CHAR(t.sueldo_base, '$999G999G999') AS sueldo,
    TO_CHAR(ROUND(
        t.sueldo_base *
        CASE 
            WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) <= 10 THEN 0.10 
            ELSE 0.15 
        END
        + CASE WHEN i.nombre_isapre = 'FONASA' THEN t.sueldo_base * 0.01 ELSE 0 END
    ), '$999G999G999') AS bono_total
FROM trabajador t
JOIN isapre i ON t.cod_isapre = i.cod_isapre
JOIN est_civil ec ON ec.numrut_t = t.numrut
WHERE ec.fecter_estcivil IS NULL
   OR ec.fecter_estcivil > SYSDATE
ORDER BY t.numrut ASC;
