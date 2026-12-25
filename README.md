# bigdata-learning

离线数仓学习与求职沉淀仓库。主线只做一件事：**电商交易域离线数仓（ODS → DWD → DWS → ADS）**，支撑 GMV、支付订单数、客单价、渠道转化、复购率 5 个指标。

## 目录结构

| 路径 | 放什么 |
|---|---|
| `01-notes/` | 学习笔记，一个主题一个 md，记踩过的坑 |
| `02-offline-dw/ddl/` | 建表 DDL（ODS / DWD / 后续 DWS、ADS） |
| `02-offline-dw/etl/` | 每日 ETL SQL（按层分文件） |
| `02-offline-dw/docs/` | 口径文档：指标怎么算、粒度是什么 |
| `02-offline-dw/quality/` | 数据质量校验 SQL |
| `02-offline-dw/tune/` | 调优前后对比记录（执行计划、耗时） |
| `03-interview/` | 项目 90 秒讲稿 + 高频追问清单 |

## 使用约定

1. 每周留 30 分钟：把本周踩的坑、想通的口径补进 `01-notes/` 和 `docs/`。
2. SQL 注释必须写清：金额单位（分）、时间格式（yyyy-MM-dd HH:mm:ss 东八区）、过滤条件口径。
3. 每个阶段完成后打勾，不铺开新东西。

## 进度

- [x] 阶段 1：环境 + HDFS/Hive 基础
- [x] 阶段 2：ODS 贴源层（`01_ods_ddl.sql`）
- [x] 阶段 2：DWD 订单粒度主表 + 明细表（`02_dwd_ddl.sql`、`02_dwd_order_info_di.sql`）
- [ ] 阶段 3：DWS 轻度汇总 + ADS 报表 + 调度
- [ ] 阶段 4：调优与质量（倾斜、小文件、对账）
- [ ] 阶段 5：换引擎（Spark SQL 对比）+ 面试讲稿定稿
