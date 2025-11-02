-- ************************************************************************************************************
-- CASO 1 *****************************************************************************************************
SELECT
    NUMFACTURA AS "N° Factura",
TO_CHAR(FECHA, 'DD "de" Month YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Emisión",
    LPAD(RUTCLIENTE, 10, '0') AS "Rut Cliente",
    NVL('$' || TO_CHAR(NETO, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS='',.'''), '$0') AS "Monto Neto",
    NVL('$' || TO_CHAR(IVA, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS='',.'''), '$0') AS "Monto Iva",
    NVL('$' || TO_CHAR(TOTAL, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS='',.'''), '$0') AS "Total Factura",
    CASE 
        WHEN NETO <= 50000 THEN 'Bajo'
        WHEN NETO BETWEEN 50001 AND 100000 THEN 'Medio'
        ELSE 'Alto'
    END AS "Categoría Monto",
    CASE 
        WHEN CODPAGO = 1 THEN 'EFECTIVO'
        WHEN CODPAGO = 2 THEN 'TARJETA DEBITO'
        WHEN CODPAGO = 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de pago"
FROM FACTURA
WHERE EXTRACT(YEAR FROM FECHA) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY FECHA DESC, NETO DESC;

-- ************************************************************************************************************
-- CASO 2 *****************************************************************************************************
SELECT
LPAD(RUTCLIENTE, 10, '*') AS "RUT Cliente",
    NOMBRE AS "Cliente",
    NVL(TO_CHAR(TELEFONO), 'Sin teléfono') AS "TELÉFONO",
    NVL(TO_CHAR(CODCOMUNA), 'Sin comuna') AS "COMUNA",
    ESTADO,
CASE
    WHEN (SALDO / CREDITO) < 0.5 THEN 
        'Bueno (' || TO_CHAR(CREDITO - SALDO, '999,999,999') || ')'
    WHEN (SALDO / CREDITO) BETWEEN 0.5 AND 0.8 THEN 
        'Regular (' || TO_CHAR(SALDO, '999,999,999') || ')'
    ELSE
        'Crítico'
END AS "Estado Crédito",
    CASE 
        WHEN MAIL IS NOT NULL AND INSTR(MAIL, '@') > 0 
        THEN SUBSTR(MAIL, INSTR(MAIL, '@') + 1)
        ELSE 'Correo no registrado'
    END AS "Dominio Correo"
FROM CLIENTE
WHERE ESTADO = 'A'
  AND CREDITO > 0
ORDER BY NOMBRE ASC;

-- ************************************************************************************************************
-- CASO 3 *****************************************************************************************************
DEFINE TIPOCAMBIO_DOLAR = 950
DEFINE UMBRAL_BAJO = 40
DEFINE UMBRAL_ALTO = 60

SELECT
    CODPRODUCTO AS "ID",
    DESCRIPCION AS "Descripción del Producto",
    NVL(TO_CHAR(VALORCOMPRADOLAR, '999,999,999.99') || ' USD', 'Sin registro') AS "Compra en USD",
    CASE 
        WHEN VALORCOMPRADOLAR IS NOT NULL 
        THEN '$' || TO_CHAR(VALORCOMPRADOLAR * &TIPOCAMBIO_DOLAR, '999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')
        ELSE 'Sin registro'
    END AS "USD convertido",
    TOTALSTOCK AS "Stock",
    CASE 
        WHEN TOTALSTOCK IS NULL THEN 'Sin datos'
        WHEN TOTALSTOCK < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN TOTALSTOCK BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        ELSE 'OK'
    END AS "Alerta Stock",
    CASE 
        WHEN TOTALSTOCK > 80 THEN '$' || TO_CHAR(VUNITARIO * 0.9, '999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')
        ELSE 'N/A'
    END AS "Precio Oferta"
FROM PRODUCTO
WHERE UPPER(DESCRIPCION) LIKE '%ZAPATO%'
  AND UPPER(PROCEDENCIA) = 'I'
ORDER BY CODPRODUCTO DESC;