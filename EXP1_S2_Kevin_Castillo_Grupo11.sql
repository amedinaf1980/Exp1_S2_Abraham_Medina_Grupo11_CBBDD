-- Caso 1. Análisis de facturas
SELECT
    NUMFACTURA AS "N° Factura",
    TO_CHAR(FECHA, 'DD "de" Month YYYY') AS "Fecha Emisión",
    LPAD(RUTCLIENTE, 10, 0) AS "RUT Cliente",
    TO_CHAR(NETO, '$9G999G999') AS "Monto Neto",
    TO_CHAR(IVA, '$9G999G999') AS "Monto Iva",
    TO_CHAR((NETO + IVA), '$9G999G999') AS "Total Factura",
    CASE
        WHEN (NETO + IVA) >= 0 AND (NETO + IVA) <= 50000 THEN 'Bajo'
        WHEN (NETO + IVA) >= 50001 AND (NETO + IVA) <= 100000 THEN 'Medio'
        WHEN (NETO + IVA) > 100000 THEN 'Alto'
    END AS "Categoría Monto",

    CASE
        WHEN (CODPAGO) = 1 THEN 'EFECTIVO'
        WHEN (CODPAGO) = 2 THEN 'TARJETA DEBITO'
        WHEN (CODPAGO) = 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de pago"
FROM FACTURA
ORDER BY FECHA DESC;

-- Caso 2. Clasificación de cliente
SELECT
    LPAD(RUTCLIENTE, 12, '*') AS "RUT",
    INITCAP(NOMBRE) AS "Cliente",
    NVL(TO_CHAR(TELEFONO), 'Sin teléfono') AS "TELÉFONO",
    NVL(TO_CHAR(CODCOMUNA), 'Sin comúna') AS "COMUNA",
    ESTADO,
    CASE
        WHEN (SALDO / CREDITO) < 0.5 THEN 'Bueno (' || TO_CHAR((CREDITO - SALDO), '$9G999G999') || ')'
        WHEN (SALDO / CREDITO) >= 0.5 AND (SALDO / CREDITO) >= 0.8
            THEN 'Regular (' || TO_CHAR(SALDO, '$9G999G999') || ')'
        ELSE 'Crítico'
    END AS "Estado Crédito",
    NVL(SUBSTR(MAIL, INSTR(MAIL, '@') + 1), 'Correo no registrado') AS "Dominio Correo"
FROM CLIENTE
WHERE ESTADO = 'A'
ORDER BY NOMBRE ASC;

-- Caso 3. Stock de  producto
SELECT
    CODPRODUCTO AS "ID",
    INITCAP(DESCRIPCION) AS "Descripción de Producto",
    CASE
        WHEN VALORCOMPRADOLAR IS NULL THEN LPAD('Sin registro', 15)
        ELSE LPAD(TO_CHAR(VALORCOMPRADOLAR, 'TM9') || ' USD', 15)
    END AS "Compra en USD",

    CASE
        WHEN VALORCOMPRADOLAR IS NULL THEN LPAD('Sin registro', 17)
        ELSE LPAD(TO_CHAR(VALORCOMPRADOLAR * &TIPO_CAMBIO, '$9G999G999') || ' PESOS', 17)
    END AS "USD convertido",

    TOTALSTOCK AS "Stock",

    CASE
        WHEN TOTALSTOCK IS NULL THEN 'Sin datos'
        WHEN TOTALSTOCK < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN TOTALSTOCK <= &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        ELSE 'OK'
    END AS "Alerta stock",

    CASE
        WHEN TOTALSTOCK > 80 THEN TO_CHAR(VUNITARIO * 0.9, '$9G999G999')
        ELSE LPAD('NA', 11)
    END AS "Precio oferta"

FROM PRODUCTO
WHERE DESCRIPCION LIKE '%ZAPATO%' AND PROCEDENCIA = 'I'
ORDER BY CODPRODUCTO DESC;
