-- =============================================
-- ODS 层建表 DDL（Hive 3.x）
-- 规范：贴源、按天分区、外部表、ORC + SNAPPY
-- 金额单位：分   时间格式：yyyy-MM-dd HH:mm:ss 东八区
-- =============================================

CREATE DATABASE IF NOT EXISTS ods;

-- 1) 订单主表（增量）：每个 dt 分区存当日 update_time 落在该日的变更记录
CREATE EXTERNAL TABLE IF NOT EXISTS ods.ods_order_di (
  order_id      BIGINT  COMMENT '订单ID，源表主键',
  user_id       BIGINT  COMMENT '下单用户ID',
  pay_amount    BIGINT  COMMENT '实付金额，单位：分',
  order_status  STRING  COMMENT '1待付 2已付 3已取消 4已退款',
  create_time   STRING  COMMENT '下单时间 yyyy-MM-dd HH:mm:ss 东八区',
  update_time   STRING  COMMENT '源表最后更新时间，用于增量抽取'
)
PARTITIONED BY (dt STRING COMMENT '业务日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY', 'external.table.purge'='false')
LOCATION '/warehouse/ods.db/ods_order_di';

-- 2) 订单明细（增量）
CREATE EXTERNAL TABLE IF NOT EXISTS ods.ods_order_item_di (
  order_id      BIGINT  COMMENT '订单ID',
  sku_id        BIGINT  COMMENT '商品SKU ID',
  item_qty      INT     COMMENT '购买件数',
  item_price    BIGINT  COMMENT '成交单价，单位：分',
  update_time   STRING  COMMENT '源表最后更新时间 yyyy-MM-dd HH:mm:ss 东八区'
)
PARTITIONED BY (dt STRING COMMENT '业务日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY', 'external.table.purge'='false')
LOCATION '/warehouse/ods.db/ods_order_item_di';

-- 3) 支付流水（增量）
CREATE EXTERNAL TABLE IF NOT EXISTS ods.ods_payment_di (
  pay_id        BIGINT  COMMENT '支付流水ID，源表主键',
  order_id      BIGINT  COMMENT '订单ID',
  pay_amount    BIGINT  COMMENT '支付金额，单位：分',
  pay_time      STRING  COMMENT '支付时间 yyyy-MM-dd HH:mm:ss 东八区',
  pay_channel   STRING  COMMENT '支付渠道',
  update_time   STRING  COMMENT '源表最后更新时间 yyyy-MM-dd HH:mm:ss 东八区'
)
PARTITIONED BY (dt STRING COMMENT '业务日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY', 'external.table.purge'='false')
LOCATION '/warehouse/ods.db/ods_payment_di';

-- 4) 用户表（每日全量快照）
CREATE EXTERNAL TABLE IF NOT EXISTS ods.ods_user_df (
  user_id       BIGINT  COMMENT '用户ID，源表主键',
  reg_time      STRING  COMMENT '注册时间 yyyy-MM-dd HH:mm:ss 东八区',
  phone_hash    STRING  COMMENT '手机号脱敏哈希，不存明文',
  reg_channel   STRING  COMMENT '注册渠道',
  update_time   STRING  COMMENT '源表最后更新时间 yyyy-MM-dd HH:mm:ss 东八区'
)
PARTITIONED BY (dt STRING COMMENT '快照日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY', 'external.table.purge'='false')
LOCATION '/warehouse/ods.db/ods_user_df';

-- 5) 商品SKU表（每日全量快照）
CREATE EXTERNAL TABLE IF NOT EXISTS ods.ods_sku_df (
  sku_id        BIGINT  COMMENT 'SKU ID，源表主键',
  spu_id        BIGINT  COMMENT 'SPU ID',
  category_id   BIGINT  COMMENT '品类ID',
  update_time   STRING  COMMENT '源表最后更新时间 yyyy-MM-dd HH:mm:ss 东八区'
)
PARTITIONED BY (dt STRING COMMENT '快照日期 yyyy-MM-dd 东八区')
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY', 'external.table.purge'='false')
LOCATION '/warehouse/ods.db/ods_sku_df';
