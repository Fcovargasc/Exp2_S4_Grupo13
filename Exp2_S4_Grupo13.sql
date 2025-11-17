--caso 1
-- este caso por mas que se trato fue imposible hacer que calsara con el ejemplo de la figura 2 
-- asique se hizo para que cumpliera lo que se pide solo que no se asemeja a la figura 2
SELECT  
    t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno AS "Nombre Completo Trabajador",
    REGEXP_REPLACE(TO_CHAR(t.numrut, 'FM999G999G999'), ',', '.') || '-' || t.dvrut AS "RUT Trabajador",
    UPPER(tt.desc_categoria) AS "Tipo Trabajador",
    INITCAP(c.nombre_ciudad) AS "Ciudad Trabajador",
    '$' || REGEXP_REPLACE(TO_CHAR(t.sueldo_base,'FM999G999G999'), ',', '.') AS "Sueldo Base"

FROM trabajador t

JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad

LEFT JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria

WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY 
    c.nombre_ciudad DESC,
    t.sueldo_base ASC;
    
    -- caso 2 
    SELECT  
       REGEXP_REPLACE(TO_CHAR(t.numrut, 'FM999G999G999'), ',', '.') || '-' || t.dvrut AS "RUT Trabajador",
       UPPER(t.nombre || ' ' || t.appaterno) AS "Nombre Trabajador",
       COUNT(tc.nro_ticket) AS "Total Tickets",
       TO_CHAR(SUM(tc.monto_ticket), 'L9G999G999G990') AS "Total Vendido",
       TO_CHAR(SUM(ct.valor_comision), 'L9G999G999G990') AS "Comisión Total",
       UPPER(tt.desc_categoria) AS "Tipo Trabajador",
       INITCAP(c.nombre_ciudad) AS "Ciudad Trabajador"

FROM trabajador t

JOIN tickets_concierto tc ON t.numrut = tc.numrut_t

JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket

JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria

JOIN comuna_ciudad c ON t.id_ciudad = c.id_ciudad

WHERE UPPER(tt.desc_categoria) = 'CAJERO'   

GROUP BY 
         t.numrut, t.dvrut,
         t.nombre, t.appaterno, t.apmaterno,
         tt.desc_categoria,
         c.nombre_ciudad

HAVING SUM(tc.monto_ticket) > 50000         

ORDER BY SUM(tc.monto_ticket) DESC;

--caso 3
SELECT 
    REPLACE(TO_CHAR(t.numrut,'FM999G999G999'), ',', '.') AS "RUT Trabajador",
    
    INITCAP(t.nombre||' '|| t.appaterno || ' ' || t.apmaterno) AS "Trabajador Nombre",
    EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",
    EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) AS "Años Antigüedad",
    COUNT(af.numrut_t) AS "Num. Cargas Familiares",
    i.nombre_isapre AS "Nombre Isapre",
   '$'||REPLACE( TO_CHAR(t.sueldo_base, 'FM999G999G999'), ',', '.') AS "Sueldo Base",
    CASE 
        WHEN i.nombre_isapre = 'FONASA' THEN '$'||REPLACE(TO_CHAR(t.sueldo_base * 0.01, 'FM999G999'), ',', '.')
        ELSE '0'
    END AS "Bono Fonasa",
    CASE 
        WHEN EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing) <= 10 THEN TO_CHAR(t.sueldo_base * 0.10, 'FM999G999')
        ELSE '$'||REPLACE(TO_CHAR(t.sueldo_base * 0.15, 'FM999G999'), ',', '.')
    END AS "Bono Antigüedad",
    a.nombre_afp AS "Nombre AFP",
    e.desc_estcivil AS "Estado Civil"
FROM 
    trabajador t
 JOIN 
    isapre i ON t.cod_isapre = i.cod_isapre
 JOIN 
    afp a ON t.cod_afp = a.cod_afp
 JOIN 
    est_civil ec ON t.numrut = ec.numrut_t
 JOIN 
    estado_civil e ON ec.id_estcivil_est = e.id_estcivil
LEFT JOIN 
    asignacion_familiar af ON t.numrut = af.numrut_t
WHERE 
    ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE
GROUP BY 
    t.numrut, t.dvrut, t.appaterno, t.apmaterno, t.nombre, t.fecing, t.sueldo_base, 
    i.nombre_isapre, a.nombre_afp, e.desc_estcivil
ORDER BY 
    t.numrut ASC;