# 爬虫知识体系参考手册

> 面向 Python 爬虫学习、项目开发、故障排查与面试准备。示例默认用于合法、授权的数据采集场景。

## 零点五、给爬虫初学者的学习建议

### 推荐路线

| 阶段 | 学习内容 | 阶段目标 |
|------|----------|----------|
| 基础 | HTTP、requests、XPath、JSON、文件存储 | 能采集静态页面和公开 API |
| 进阶 | Scrapy、异步、代理、浏览器自动化 | 能处理常见动态页面和限频 |
| 高级 | JS 逆向、APP 抓包、分布式、监控 | 能构建稳定、可维护的采集系统 |

### 学习原则

- 从一个可运行的小案例开始，再逐步增加并发、代理和存储。
- 先分析网络请求，再决定是否使用浏览器自动化。
- 遇到 `403`、`429`、空数据时，先保存请求与响应证据，不要盲改参数。
- 优先阅读官方文档；博客和视频用于补充案例，不替代一手资料。

## 一、HTTP 协议核心

### 请求与响应

```text
请求行: GET /api/items?page=1 HTTP/1.1
请求头: Host / User-Agent / Cookie / Content-Type
空行
请求体: POST、PUT 等方法携带的数据

状态行: HTTP/1.1 200 OK
响应头: Content-Type / Set-Cookie / Cache-Control
空行
响应体: HTML / JSON / 图片 / 文件
```

### 常见状态码

| 状态码 | 含义 | 排查方向 |
|--------|------|----------|
| 200 | 请求成功 | 检查响应内容是否符合预期 |
| 301/302 | 重定向 | 查看 `response.history` 和最终 URL |
| 401 | 未认证 | 检查 Token、Cookie、登录状态 |
| 403 | 禁止访问 | 检查请求头、权限、频率与风控 |
| 404 | 资源不存在 | 检查 URL 和参数 |
| 429 | 请求过多 | 降低并发、退避重试、检查配额 |
| 500/502/503 | 服务端异常 | 有界重试并记录响应 |

## 二、requests 核心用法

### 会话、参数与异常处理

```python
import requests

session = requests.Session()
session.headers.update({"User-Agent": "Mozilla/5.0"})

try:
    response = session.get(
        "https://httpbin.org/get",
        params={"page": 1},
        timeout=(5, 15),
    )
    response.raise_for_status()
    data = response.json()
except requests.RequestException as error:
    print(f"request failed: {error}")
```

### POST 数据类型

```python
# application/x-www-form-urlencoded
response = session.post(url, data={"page": 1}, timeout=15)

# application/json
response = session.post(url, json={"page": 1}, timeout=15)
```

### 响应读取

| 属性或方法 | 适用数据 |
|------------|----------|
| `response.text` | 已解码文本 |
| `response.content` | 图片、视频、压缩包等字节数据 |
| `response.json()` | JSON 响应 |
| `response.headers` | 响应头 |
| `response.cookies` | 响应 Cookie |

### 常见错误

- 所有请求都设置连接和读取超时。
- 不要把 `verify=False` 当作长期解决方案。
- 不要把浏览器复制出的全部请求头永久硬编码。
- Cookie、Token、代理凭据应从环境变量或配置文件读取。

## 二点五、httpx 核心用法

`httpx` 支持同步、异步、连接池和 HTTP/2，API 风格接近 `requests`。

```python
import asyncio
import httpx

async def fetch(client, url):
    response = await client.get(url)
    response.raise_for_status()
    return response.json()

async def main():
    timeout = httpx.Timeout(15.0, connect=5.0)
    async with httpx.AsyncClient(timeout=timeout, http2=True) as client:
        urls = [f"https://httpbin.org/get?page={page}" for page in range(1, 4)]
        return await asyncio.gather(*(fetch(client, url) for url in urls))

results = asyncio.run(main())
```

| 对比项 | requests | httpx |
|--------|----------|-------|
| 原生异步 | 不支持 | `AsyncClient` |
| HTTP/2 | 不支持 | 支持 |
| API 风格 | 简单成熟 | 与 requests 相近 |

## 二点六、urllib 标准库

无法安装第三方包时，可以使用 Python 标准库 `urllib`。

```python
import json
from urllib.parse import urlencode
from urllib.request import Request, urlopen

query = urlencode({"page": 1})
request = Request(
    f"https://httpbin.org/get?{query}",
    headers={"User-Agent": "Mozilla/5.0"},
)

with urlopen(request, timeout=15) as response:
    data = json.loads(response.read().decode("utf-8"))
```

## 三、XPath 速查

| 表达式 | 含义 |
|--------|------|
| `//div` | 任意位置的 `div` |
| `//a/@href` | 所有链接地址 |
| `//h1/text()` | `h1` 的直接文本 |
| `//div[contains(@class, "item")]` | class 包含 `item` |
| `//li[position() <= 5]` | 前 5 个 `li` |
| `.//text()` | 当前节点下全部文本节点 |
| `normalize-space(.)` | 合并并清理节点文本空白 |

## 三点五、XPath 跨节点与 HTML 语法注意事项

```python
from lxml import etree

tree = etree.HTML(html_text)
for node in tree.xpath('//li[contains(@class, "item")]'):
    title = node.xpath('normalize-space(.//a)')
    href = node.xpath('string(.//a/@href)')
    print(title, href)
```

### 注意事项

- 相对当前节点查询时使用 `.//`，避免每次回到文档根节点。
- 浏览器可能自动修复非法 HTML，Elements 面板结构不一定等于原始响应。
- `p` 标签不能合法包含 `div`、`h1` 等块级元素，错误嵌套会改变 DOM。
- 列表字段缺失时，优先使用 `string()` 或显式默认值，避免索引越界。

## 四、Scrapy 架构

```text
Spider -> Engine -> Scheduler -> Downloader
   ^         |                       |
   |         +---- Item Pipeline <---+
   +-------------- Response ----------
```

| 组件 | 职责 |
|------|------|
| Spider | 产生请求、解析响应 |
| Scheduler | 请求队列与优先级 |
| Downloader | 执行网络请求 |
| Middleware | 拦截和修改请求、响应 |
| Pipeline | 清洗、验证、持久化 Item |

```python
ROBOTSTXT_OBEY = True
DOWNLOAD_DELAY = 1
CONCURRENT_REQUESTS = 16
RETRY_TIMES = 3
AUTOTHROTTLE_ENABLED = True
```

## 四点五、Scrapy 环境搭建与版本兼容

```bash
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install scrapy
scrapy startproject crawler
cd crawler
scrapy genspider example example.com
scrapy crawl example
```

### 兼容性原则

- 新项目优先安装当前稳定版，不要无理由固定老版本。
- 只有复现历史课程项目时，才按课程锁定 Python、Scrapy、Twisted 等版本。
- 使用 `pip freeze` 或锁文件记录验证过的依赖组合。

## 四点六、scrapy-redis 分布式爬虫配置

```python
SCHEDULER = "scrapy_redis.scheduler.Scheduler"
DUPEFILTER_CLASS = "scrapy_redis.dupefilter.RFPDupeFilter"
SCHEDULER_PERSIST = True
SCHEDULER_QUEUE_CLASS = "scrapy_redis.queue.PriorityQueue"
REDIS_URL = "redis://127.0.0.1:6379/0"
```

### 生产检查

- Redis 不暴露到公网，并配置认证、网络隔离与持久化策略。
- 所有节点使用一致的 Spider 代码和配置版本。
- 监控队列长度、失败率、重复率和单节点吞吐。
- 为任务定义停止条件，避免无限生产请求。

## 五、反爬对抗策略层级

| 层级 | 常见机制 | 合规排查方向 |
|------|----------|--------------|
| L1 | User-Agent、Referer | 补全必要请求头 |
| L2 | IP 限频 | 降低速率、指数退避 |
| L3 | Cookie、Session | 合法登录并维护会话 |
| L4 | 动态 Token | 分析前端调用链和参数来源 |
| L5 | JS 渲染 | 优先寻找公开 API，再考虑浏览器 |
| L6 | 验证码 | 人工处理或取得站点授权 |
| L7 | TLS、浏览器指纹 | 使用真实浏览器环境并控制频率 |
| L8 | 混淆、JSVMP | 调试与插桩定位数据流 |
| L9 | 行为风控 | 停止高风险采集，协商数据接口 |

## 六、Playwright 核心模式

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as playwright:
    browser = playwright.chromium.launch(headless=True)
    context = browser.new_context(locale="zh-CN")
    page = context.new_page()
    page.goto("https://example.com", wait_until="domcontentloaded")
    page.locator(".item").first.wait_for()
    titles = page.locator(".item").all_inner_texts()
    browser.close()
```

### 优化原则

- 等待具体元素或响应，不要把 `networkidle` 当作默认等待策略。
- 使用 `page.route()` 拦截非必要图片、字体和媒体资源。
- 使用 `BrowserContext` 隔离账号、Cookie 和缓存。
- 登录状态通过 `storage_state` 持久化，敏感文件不提交版本库。

## 六点五、Selenium 基础

```python
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

driver = webdriver.Chrome()
driver.get("https://example.com")
items = WebDriverWait(driver, 10).until(
    EC.presence_of_all_elements_located((By.CSS_SELECTOR, ".item"))
)
print([item.text for item in items])
driver.quit()
```

优先使用显式等待，避免固定 `sleep`。处理 iframe 时先 `switch_to.frame()`，完成后返回默认文档。

## 六点六、异步爬虫：aiohttp 与 asyncio

```python
import asyncio
import aiohttp

async def fetch(session, url, semaphore):
    async with semaphore:
        async with session.get(url) as response:
            response.raise_for_status()
            return await response.text()

async def main():
    timeout = aiohttp.ClientTimeout(total=20)
    semaphore = asyncio.Semaphore(10)
    async with aiohttp.ClientSession(timeout=timeout) as session:
        urls = [f"https://example.com/page/{page}" for page in range(1, 11)]
        return await asyncio.gather(*(fetch(session, url, semaphore) for url in urls))

pages = asyncio.run(main())
```

## 六点七、Scrapy 项目结构模板与代理中间件

```text
crawler/
|-- scrapy.cfg
`-- crawler/
    |-- items.py
    |-- middlewares.py
    |-- pipelines.py
    |-- settings.py
    `-- spiders/
```

```python
class ProxyMiddleware:
    def process_request(self, request, spider):
        proxy = spider.proxy_pool.get_proxy()
        request.meta["proxy"] = f"http://{proxy}"
```

代理失效处理应放在响应或异常回调中，并设置最大重试次数，避免死循环。

## 六点八、常见目标网站策略速查

| 网站类型 | 首选方案 | 重点 |
|----------|----------|------|
| 资讯、博客 | requests 或 Scrapy | 编码、分页、详情去重 |
| 招聘网站 | API 分析或 Playwright | 登录、滑块、增量更新 |
| 电商网站 | API 分析、浏览器辅助 | SKU、地区、价格时效 |
| 社交媒体 | 官方 API、授权数据 | 账号风控和隐私边界 |
| 短视频、APP | 抓包与授权接口 | 签名、设备环境、合规风险 |
| 海外电商 | 浏览器与住宅网络 | 地区、税费、验证码 |

## 六点九、Cookie 池、UA 池与日志

```python
import random
from loguru import logger

UA_POOL = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/125 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Chrome/125 Safari/537.36",
]

headers = {"User-Agent": random.choice(UA_POOL)}
logger.add("logs/crawler.log", rotation="100 MB", retention="30 days")
logger.info("crawler started")
```

Cookie 池记录账号、Cookie、更新时间、失败次数和有效状态。连续失败后应隔离账号，不应无限重试。

## 六点十、JS 逆向实战

### 标准流程

1. 在 Network 面板确认目标请求、参数和响应。
2. 使用 Initiator、XHR/fetch 断点定位调用链。
3. 对候选函数下断点，记录输入、输出和环境依赖。
4. 判断使用直接调用、Node 补环境、浏览器执行还是 AST 还原。
5. 使用固定测试向量验证结果，不只验证一次请求。

### 常用 Hook

```javascript
const rawFetch = window.fetch;

window.fetch = async function (...args) {
  console.log("fetch request", args);
  const response = await rawFetch.apply(this, args);
  console.log("fetch response", response.url, response.status);
  return response;
};
```

### 关键技术

| 技术 | 用途 |
|------|------|
| XHR/fetch Hook | 观察请求参数和返回值 |
| Webpack 模块定位 | 找到打包模块和导出函数 |
| Proxy 补环境 | 记录缺失的 `window`、`document`、`navigator` 属性 |
| AST 反混淆 | 常量折叠、死代码清理、控制流还原 |
| JSVMP 调试 | 跟踪虚拟指令、栈和操作数 |
| Wasm 分析 | 定位导入导出、内存和调用边界 |

不要在未授权场景绕过访问控制、验证码或付费限制。

## 六点十一、feapder 框架

`feapder` 适合快速构建轻量、分布式或批次爬虫。

```python
import feapder

class DoubanSpider(feapder.AirSpider):
    def start_requests(self):
        yield feapder.Request("https://movie.douban.com/top250")

    def parse(self, request, response):
        for node in response.xpath('//ol[@class="grid_view"]/li'):
            yield {
                "title": node.xpath('string(.//span[@class="title"][1])').extract_first(),
                "score": node.xpath('string(.//span[@class="rating_num"])').extract_first(),
            }

if __name__ == "__main__":
    DoubanSpider().start()
```

| 类型 | 适用场景 |
|------|----------|
| AirSpider | 单机轻量任务 |
| Spider | Redis 分布式任务 |
| BatchSpider | 周期批次和增量任务 |

## 七、面试高频题

| 问题 | 回答要点 |
|------|----------|
| Scrapy 如何去重 | 请求规范化、指纹、DupeFilter、持久化范围 |
| 如何做增量爬取 | 业务主键、更新时间、水位线、幂等写入 |
| 如何设计分布式爬虫 | 队列、去重、分片、重试、监控、停止条件 |
| asyncio 与线程区别 | 协作式调度、I/O 密集、阻塞调用隔离 |
| 代理池如何设计 | 获取、验证、评分、淘汰、限流、监控 |
| JS 参数如何定位 | 请求对比、调用栈、断点、Hook、测试向量 |
| 如何优化性能 | 先测瓶颈，再调并发、连接池、解析和存储 |

## 八、项目结构建议

```text
crawler_project/
|-- crawler/
|-- config/
|-- tests/
|-- scripts/
|-- data/
|-- logs/
|-- requirements.txt
`-- README.md
```

配置、凭据、业务代码、存储代码和测试应分离。数据目录与日志目录不提交大文件。

## 九、CSS Selector 速查

| CSS | XPath |
|-----|-------|
| `.item` | `//*[contains(@class, "item")]` |
| `#main` | `//*[@id="main"]` |
| `ul > li` | `//ul/li` |
| `a[href]` | `//a[@href]` |
| `a::attr(href)` | `//a/@href` |
| `.title::text` | `//*[contains(@class, "title")]/text()` |

## 十、Scrapy 中间件详解

| 钩子 | 用途 |
|------|------|
| `process_request` | 请求头、代理、认证信息 |
| `process_response` | 状态码检查、响应替换、重试 |
| `process_exception` | 超时、代理失败、网络错误 |
| Spider Middleware | 修改 Spider 输入与输出 |

中间件只处理横切逻辑；页面字段解析应留在 Spider 或独立解析器中。

## 十一、编码问题深度指南

1. 优先读取响应头中的 charset。
2. HTML 可结合 `<meta charset>` 判断编码。
3. `response.apparent_encoding` 只能作为猜测结果。
4. 文件读写显式指定 `encoding="utf-8"`。
5. Windows PowerShell 5.1 对无 BOM UTF-8 脚本兼容较差，脚本优先使用 ASCII 文案或显式编码。

## 十二、Playwright 完整等待策略

| 等待方式 | 使用场景 |
|----------|----------|
| `locator.wait_for()` | 等待目标元素出现或隐藏 |
| `page.wait_for_response()` | 等待特定接口返回 |
| `expect_download()` | 等待下载 |
| `expect_popup()` | 等待新窗口 |
| `wait_for_load_state()` | 等待文档阶段，不替代业务条件 |

等待应绑定业务信号。固定休眠只用于诊断，不作为稳定性方案。

## 十三、常见错误模式及根因速查

| 错误 | 常见根因 | 首要检查 |
|------|----------|----------|
| `ConnectionError` | DNS、网络、代理失效 | 不使用代理重试一次 |
| `SSLError` | 证书链、代理中间人 | 证书与系统时间 |
| `Timeout` | 目标慢、并发高、代理差 | 分离连接和读取超时 |
| `JSONDecodeError` | 返回 HTML 或空内容 | 状态码、Content-Type、响应前 500 字符 |
| `KeyError` | 数据结构变化 | 保存失败样本并使用 `.get()` |
| Selector 为空 | DOM 变化、JS 渲染、上下文错误 | 原始响应与浏览器 DOM 对比 |

## 十四、Docker 与 scrapyd 部署

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["scrapy", "crawl", "example"]
```

```yaml
services:
  crawler:
    build: .
    volumes:
      - ./data:/app/data
      - ./logs:/app/logs
    depends_on:
      - redis
  redis:
    image: redis:7-alpine
```

```bash
pip install scrapyd scrapyd-client
scrapyd-deploy production -p crawler
curl http://server:6800/schedule.json -d project=crawler -d spider=example
```

部署前确认依赖锁定、配置注入、日志轮转、健康检查、任务停止和数据备份。

## 十五、代理池设计

| 方案 | 稳定性 | 适用场景 |
|------|--------|----------|
| 免费代理 | 低 | 学习和临时测试 |
| 付费 API | 中 | 中小规模任务 |
| 数据中心代理 | 中高 | 公开站点批量请求 |
| 住宅代理 | 高 | 地区敏感且已获授权的场景 |
| 自建池 | 取决于来源 | 需要自定义评分和调度 |

### 生命周期

1. 获取代理并校验格式。
2. 使用目标域名或同区域探测接口验证。
3. 按成功率、延迟、最近失败时间评分。
4. 失败降级，连续失败淘汰。
5. 监控可用量和封禁率。

## 十六、常用调试命令

```bash
curl -v -A "Mozilla/5.0" "https://example.com"
curl -I "https://example.com"
curl -b "session=abc" "https://example.com/api"
curl -x "http://127.0.0.1:7890" "https://httpbin.org/ip"
scrapy shell "https://example.com"
```

浏览器中优先使用 Copy as cURL 保存可复现请求，再逐项删除不必要的头和参数。

## 十七、常用监控指标

| 指标 | 说明 |
|------|------|
| 请求成功率 | 2xx 请求占比 |
| 解析成功率 | 核心字段完整的 Item 占比 |
| 重试率 | 网络、限频或代理问题信号 |
| 代理可用率 | 代理池健康度 |
| 队列长度 | 任务积压程度 |
| 每分钟 Item 数 | 端到端吞吐 |
| 数据重复率 | 去重和增量策略质量 |

## 十八、知识体系全景图

```text
HTTP -> requests/httpx -> 解析 -> 存储
  |          |             |
  |          +-> Scrapy ---+-> 调度与监控
  |          +-> asyncio
  +-> DevTools -> Playwright/Selenium -> JS 逆向
                              |
                              +-> 代理、Cookie、风控分析
```

## 十八点五、法律法规红线速查

### 禁止事项

- 未经授权访问账号、后台、私有接口或受保护数据。
- 绕过付费、验证码、权限控制或技术保护措施。
- 采集、买卖或传播敏感个人信息。
- 通过高并发影响目标系统稳定性。
- 忽视服务条款、robots、著作权和数据库权益。

### 合规检查

1. 明确数据来源、用途、保存期限和访问人员。
2. 取得必要授权并遵守站点条款。
3. 只采集完成业务目标所需的最少字段。
4. 设置限速、停止条件、审计日志和删除机制。
5. 涉及个人信息、商业秘密或跨境数据时咨询专业法律意见。

## 十九、爬虫工程师完整技术栈全景

| 维度 | 核心技术 | 进阶技术 |
|------|----------|----------|
| 语言 | Python、SQL、JavaScript | Java、Go、Shell |
| HTTP | requests、httpx、aiohttp | HTTP/2、TLS、缓存、代理协议 |
| 解析 | lxml、XPath、CSS、BeautifulSoup | parsel、JSONPath、正则边界 |
| 框架 | Scrapy、Playwright、Selenium | feapder、scrapy-redis |
| 逆向 | DevTools、Hook、Node 补环境 | AST、JSVMP、Wasm、Frida |
| 存储 | CSV、JSON、MySQL、MongoDB | Redis、Elasticsearch、对象存储 |
| 调度 | cron、APScheduler | Celery、Kafka、Airflow |
| 工程化 | Git、Docker、日志、测试 | Kubernetes、CI/CD、可观测性 |

### 招聘 JD 高频能力

| 级别 | 常见要求 |
|------|----------|
| 初级 | Python、HTTP、requests、XPath、MySQL、基础 Linux |
| 中级 | Scrapy、异步、代理池、浏览器自动化、Redis、Docker |
| 高级 | JS/APP 逆向、分布式、风控分析、架构与监控 |

## 二十、参考资源与外部链接大全

### 官方文档

- Python: https://docs.python.org/3/
- requests: https://requests.readthedocs.io/
- httpx: https://www.python-httpx.org/
- aiohttp: https://docs.aiohttp.org/
- Scrapy: https://docs.scrapy.org/
- Playwright Python: https://playwright.dev/python/
- Selenium: https://www.selenium.dev/documentation/
- lxml: https://lxml.de/
- feapder: https://feapder.com/
- mitmproxy: https://docs.mitmproxy.org/
- Frida: https://frida.re/docs/

### 教学与社区

- MDN HTTP: https://developer.mozilla.org/docs/Web/HTTP
- Stack Overflow Web Scraping: https://stackoverflow.com/questions/tagged/web-scraping
- GitHub Topics Web Scraping: https://github.com/topics/web-scraping
- 掘金: https://juejin.cn/
- CSDN: https://www.csdn.net/
- 哔哩哔哩: https://www.bilibili.com/
- 吾爱破解: https://www.52pojie.cn/
- 看雪: https://bbs.kanxue.com/

### 开源项目

- Scrapy: https://github.com/scrapy/scrapy
- Playwright Python: https://github.com/microsoft/playwright-python
- feapder: https://github.com/Boris-code/feapder
- curl_cffi: https://github.com/lexiforest/curl_cffi
- proxy_pool: https://github.com/jhao104/proxy_pool
- ddddocr: https://github.com/sml2h3/ddDDocr
- awesome-web-scraping: https://github.com/lorien/awesome-web-scraping

### 抓包与调试工具

- Chrome DevTools: https://developer.chrome.com/docs/devtools/
- Firefox DevTools: https://firefox-source-docs.mozilla.org/devtools-user/
- mitmproxy: https://mitmproxy.org/
- Wireshark: https://www.wireshark.org/
- Charles: https://www.charlesproxy.com/
- Fiddler: https://www.telerik.com/fiddler/
- Postman: https://www.postman.com/

### 主动检索顺序

1. 先查本手册对应章节，明确已有原理和排查路径。
2. 手册无法覆盖时，调用 `anysearch` 主动搜索官方文档、GitHub Issues、Stack Overflow 或技术社区。
3. 用户提供 URL 时，调用 `anysearch extract` 读取页面内容，不要求用户复制正文。
4. 多个方向都可能相关时，调用 `anysearch batch_search` 并行检索，再筛选最可信来源。
5. 回答时总结结论、来源链接、适用边界和验证步骤，不把“你去搜某关键词”当作最终答复。
6. 只有在 anysearch 不可用、网络失败、额度耗尽或查询包含敏感信息时，才说明无法主动检索的原因，并询问用户是否需要手动查询建议。

## 二十一点、浏览器开发者工具速查

| 面板 | 主要用途 |
|------|----------|
| Elements | 检查渲染后的 DOM 和样式 |
| Console | 验证 JS 表达式和观察日志 |
| Sources | 搜索源码、断点、调用栈、局部变量 |
| Network | 请求头、参数、响应、Initiator、时序 |
| Application | Cookie、Storage、Service Worker、缓存 |

### Network 分析流程

1. 清空记录并开启 Preserve log。
2. 过滤 Fetch/XHR，执行一次最小业务操作。
3. 检查 URL、Method、Headers、Payload、Response。
4. 查看 Initiator 调用链定位请求发起位置。
5. Copy as cURL 保存可复现样本。
6. 对比成功与失败请求，只保留必要差异。

### Sources 调试流程

1. 使用参数名、接口路径或响应字段搜索源码。
2. 对 XHR/fetch 或关键函数设置断点。
3. 单步观察参数生成、闭包变量和返回值。
4. 使用 Snippets 保存临时 Hook，避免直接修改线上代码。
5. 记录稳定测试向量，验证逆向结果是否可重复。
