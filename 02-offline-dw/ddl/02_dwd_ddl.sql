-- =============================================
-- DWD 层建表 DDL（Hive 3.x，内部表）
-- 粒度先行：订单粒度主表 与 订单明细粒度表 分开
-- 金额单位：分   时间格式：yyyy-MM-dd HH:mm:ss 东八区
-- =============================================

CREATE DATABASE IF NOT EXISTS dwd;

-- 1) 订单粒度主表：粒度 = 一个订单（order_id）
CREATE TABLE IF NOT EXISTS dwd.dwd_order_info_di (
  order_id      BIGINT  COMMENT '订单ID，本表粒度主键',
  user_id       BIGINT  COMMENT '下单用户ID',
  pay_amount    BIGINT  COMMENT '订单实付金额，单位：分',
  order_status  STRING  COMMENT '1待付 2已付 3已取消 4已退款',
  create_time   STRING  COMMENT '下单时间 yyyy-MM-dd HH:mm:ss 东八区',
  update_time   STRING  COMMENT '源表最后更新时间，用于增量去重',
  reg_channel   STRING  COMMENT '用户注册渠道，退化自 ods_user_df',
  etl_time      STRING  COMMENT 'ETL 处理时间，用于排障'
)
PARTITIONED BY (dt STRING COMMENT '快照日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

-- 2) 订单明细表：粒度 = 一个订单的一个 SKU（order_id + sku_id）
-- 注意：不放订单级 pay_amount，避免明细行重复汇总
CREATE TABLE IF NOT EXISTS dwd.dwd_order_detail_di (
  order_id      BIGINT  COMMENT '订单ID',
  sku_id        BIGINT  COMMENT '商品SKU ID',
  item_qty      INT     COMMENT '购买件数',
  item_price    BIGINT  COMMENT '成交单价，单位：分',
  item_amount   BIGINT  COMMENT '明细金额=item_qty*item_price，单位：分',
  category_id   BIGINT  COMMENT '品类ID，退化自 ods_sku_df'
)
PARTITIONED BY (dt STRING COMMENT '数据日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
