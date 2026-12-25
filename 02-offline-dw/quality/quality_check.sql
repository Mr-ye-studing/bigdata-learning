-- =============================================
-- 数据质量校验 SQL
-- 参数：${biz_date} 业务日期 yyyy-MM-dd（东八区）
-- 约定：每段注释写明期望结果；异常即告警并阻断下游调度
-- =============================================

-- ---------- ODS 层 ----------

-- O1) 分区非空 + 行数波动（与近 7 日均值比对，突降 30% 告警）
SELECT dt, COUNT(1) AS cnt
FROM ods.ods_order_di
WHERE dt = '${biz_date}'
GROUP BY dt;

-- O2) 主键唯一：期望返回 0 行
SELECT order_id, COUNT(1) AS c
FROM ods.ods_order_di
WHERE dt = '${biz_date}'
GROUP BY order_id HAVING c > 1
LIMIT 10;

-- O3) 金额非空与非负：期望 bad_cnt = 0
SELECT COUNT(1) AS bad_cnt
FROM ods.ods_order_di
WHERE dt = '${biz_date}'
  AND (pay_amount IS NULL OR pay_amount < 0);

-- ---------- DWD 层 ----------

-- D1) 粒度唯一：期望返回 0 行
SELECT order_id, COUNT(*) AS c
FROM dwd.dwd_order_info_di
WHERE dt = '${biz_date}'
GROUP BY order_id HAVING c > 1
LIMIT 10;

-- D2) 行数波动：全量快照应与昨日接近（突降 / 暴增都告警）
SELECT dt, COUNT(*) AS cnt
FROM dwd.dwd_order_info_di
WHERE dt IN (date_sub('${biz_date}', 1), '${biz_date}')
GROUP BY dt;

-- D3) GMV 金额汇总（元）：与昨日 + 当日增量去重后金额、与财务口径人工对账
SELECT SUM(pay_amount) / 100.0 AS gmv_yuan
FROM dwd.dwd_order_info_di
WHERE dt = '${biz_date}'
  AND order_status = '2';

-- D4) 状态枚举合法：期望 returns 0
SELECT COUNT(*) AS bad_cnt
FROM dwd.dwd_order_info_di
WHERE dt = '${biz_date}'
  AND order_status NOT IN ('1','2','3','4');
