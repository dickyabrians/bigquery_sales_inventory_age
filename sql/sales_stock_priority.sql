WITH stock_clean AS (
  SELECT
        SPO,
        Product,
        Qty,
        Unit,
        SAFE_CAST(REPLACE(CAST(Stock AS STRING), ',', '.') AS NUMERIC) AS stock
    FROM `bigquery-project-dicky.sales_priority.stock_finished_good`
    WHERE SAFE_CAST(REPLACE(CAST(Stock AS STRING), ',', '.') AS NUMERIC) > 0
      AND SPO     IS NOT NULL
      AND Product IS NOT NULL
      AND Qty     IS NOT NULL
      AND Unit    IS NOT NULL
      AND Unit    <> 'FTK'
      AND SPO     NOT LIKE '%M%'
      AND SPO     NOT LIKE '%S%'
),

inbound_agg AS (
  SELECT
      `SPO#`                                        AS spo,
      MIN(Tgl)                                      AS first_inbound
    FROM `bigquery-project-dicky.sales_priority.in_finished_good_date`
    WHERE `SPO#` IS NOT NULL
      AND Tgl  IS NOT NULL
    GROUP BY `SPO#`
),

sales_clean AS (
  SELECT                                                                     
        `SPO#`                                      AS spo,
        SAFE_CAST(REPLACE(CAST(`Qty SPO` AS STRING), ',', '.') AS NUMERIC) AS qty_schedule
    FROM `bigquery-project-dicky.sales_priority.sales_schedule`
    WHERE `SPO#` IS NOT NULL
      AND `SPO#` != ''
)

SELECT
    s.SPO                                           AS order_id,
    s.Product                                       AS order_product,
    s.Unit                                          AS product_unit,
    s.stock,
    i.first_inbound,
    DATE_DIFF(CURRENT_DATE(), i.first_inbound, DAY)             AS days_in_warehouse,
    CASE
        WHEN DATE_DIFF(CURRENT_DATE(), i.first_inbound, DAY) > 365 THEN '> 1 tahun'
        WHEN DATE_DIFF(CURRENT_DATE(), i.first_inbound, DAY) > 180 THEN '181-365 hari'
        WHEN DATE_DIFF(CURRENT_DATE(), i.first_inbound, DAY) > 90  THEN '91-180 hari'
        WHEN DATE_DIFF(CURRENT_DATE(), i.first_inbound, DAY) > 30  THEN '31-90 hari'
        ELSE '<= 30 hari'
    END                                                         AS age_of_category,
    sc.qty_schedule,
    IF(sc.spo IS NULL, 'Not Scheduled', 'Scheduled')  AS shipment_status
FROM stock_clean s
LEFT JOIN inbound_agg i  ON s.SPO = i.spo
LEFT JOIN sales_clean sc ON s.SPO = sc.spo
ORDER BY days_in_warehouse DESC;
