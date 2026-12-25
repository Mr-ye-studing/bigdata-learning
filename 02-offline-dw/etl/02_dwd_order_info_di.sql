-- =============================================
-- DWD 订单粒度主表 ETL：增量合并全量 + 去重 + 清洗 + 退化维
-- 调度参数：${biz_date} 业务日期 yyyy-MM-dd（东八区）
-- 依赖：dwd.dwd_order_info_di 昨日分区、ods.ods_order_di 当日分区、ods.ods_user_df 当日分区
-- 幂等：INSERT OVERWRITE 只覆盖 dt='${biz_date}' 分区
-- =============================================

INSERT OVERWRITE TABLE dwd.dwd_order_info_di PARTITION (dt='${biz_date}')
WITH merged AS (
  -- 1) 昨日全量快照：src_rank=2，优先级低于当日增量
  SELECT order_id, user_id, pay_amount, order_status, create_time, update_time, 2 AS src_rank
  FROM dwd.dwd_order_info_di
  WHERE dt = date_sub('${biz_date}', 1)
    AND order_status IN ('1','2','3','4')
    AND pay_amount IS NOT NULL AND pay_amount >= 0
    AND user_id > 0

  UNION ALL

  -- 2) 当日 ODS 增量：src_rank=1，优先级高
  SELECT order_id, user_id, pay_amount, order_status, create_time, update_time, 1 AS src_rank
  FROM ods.ods_order_di
  WHERE dt = '${biz_date}'
    AND order_status IN ('1','2','3','4')
    AND pay_amount IS NOT NULL AND pay_amount >= 0
    AND user_id > 0
),
dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY update_time DESC, src_rank ASC
    ) AS rn
  FROM merged
)
SELECT
  d.order_id, d.user_id, d.pay_amount, d.order_status,
  d.create_time, d.update_time,
  u.reg_channel,
  date_format(current_timestamp(), 'yyyy-MM-dd HH:mm:ss') AS etl_time
FROM dedup d
LEFT JOIN ods.ods_user_df u
  ON d.user_id = u.user_id AND u.dt = '${biz_date}'
WHERE d.rn = 1;

-- =============================================
-- 明细表 ETL 骨架（按同样套路，按需取消注释使用）
-- =============================================
-- INSERT OVERWRITE TABLE dwd.dwd_order_detail_di PARTITION (dt='${biz_date}')
-- WITH dedup AS (
--   SELECT order_id, sku_id, item_qty, item_price,
--     ROW_NUMBER() OVER (PARTITION BY order_id, sku_id ORDER BY update_time DESC) AS rn
--   FROM ods.ods_order_item_di
--   WHERE dt = '${biz_date}'
--     AND order_id IS NOT NULL AND sku_id IS NOT NULL
--     AND item_qty > 0 AND item_price >= 0
-- ),
-- clean AS (
--   SELECT order_id, sku_id, item_qty, item_price,
--          CAST(item_qty AS BIGINT) * item_price AS item_amount
--   FROM dedup WHERE rn = 1
-- )
-- SELECT c.order_id, c.sku_id, c.item_qty, c.item_price, c.item_amount, s.category_id
-- FROM clean c
-- LEFT JOIN ods.ods_sku_df s
--   ON c.sku_id = s.sku_id AND s.dt = '${biz_date}';
