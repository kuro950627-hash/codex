# 投资研究工具

在 GitHub Actions 的 Investment research 页面选择 Run workflow，再选择工具。仅手动运行。公开仓库的日志和产物可能公开，请只使用公开研究对象。行情与新闻受上游网络和限流影响。

| 选项 | 手动任务 |
|---|---|
| akshare / adata | 查询江波龙、兆易创新、澜起科技最近五条日线 |
| radar | TrendRadar 按 frequency_words.txt 监控热点，保留输出三天 |
| edgar | 查询美光、闪迪和英伟达近期 SEC 文件。先在 Settings → Secrets and variables → Actions 添加 EDGAR_IDENTITY，填写真实姓名和联系邮箱 |
| last30days | 查询美光和存储芯片近一个月动态，禁用浏览器登录读取 |
| qlib / agents / cn | 分别安装验证 Qlib、TradingAgents、TradingAgents-CN，交互服务在本机运行 |

## 本地或云工作区

在仓库根目录运行，使用 Bash、Git、uv、Python 3.12 和 Node.js 22+。中文版后端另需 Python 3.11，uv 可按需安装。

    bash investment/setup.sh akshare
    bash investment/run.sh akshare

替换为表中的选项即可。setup.sh all 安装全套。安装目录 investment/.tools 被 Git 忽略。修改关键词后重新执行 setup.sh radar。每次运行 Actions 都使用新的临时环境。

- qlib 运行前设置 QLIB_DATA_DIR 指向已准备好的 Qlib 格式行情目录。run.sh qlib 初始化数据环境。
- agents 通过 run.sh agents 进入交互界面，按提示配置 Tauric 账户和模型。
- cn 需要先启动 MongoDB 和 Redis，在 investment/.tools/cn/.env 内填写数据库连接、独立的 JWT_SECRET 和 ADMIN_DEFAULT_PASSWORD，替换示例值。在两个终端分别运行 bash investment/run.sh cn 和 bash investment/run.sh frontend。通过本机 3000 端口登录后在设置中配置模型。详见 [TradingAgents-CN](https://github.com/hsliuping/TradingAgents-CN)。
- edgar 在本地使用同名环境变量。请将身份信息和密钥保存在环境变量或私有配置中。

[已有每日分析仓库](https://github.com/kuro950627-hash/daily_stock_analysis) 独立运行，已包含 AKShare 数据源。
