# 花间集 · 智能插花台（Flower Arranger Studio）

一款基于 HarmonyOS ArkTS / ArkUI 的可视化插花创意编辑与作品管理应用。用户可在虚拟花瓶画布上选择花材与配色、自由摆放调整，完成后保存到本地作品库，随时重新打开编辑、重命名或删除。

- 课程：移动应用开发基础（期末大作业）
- 选题方向：主题二 · 可视化创意编辑与作品管理系统
- 作者：周田雨（GitHub：zty-990）

## 一、功能说明

### 花艺编辑工作台
- 花材目录：玫瑰、百合、洋桔梗、朱顶红、蝴蝶兰、绣球、康乃馨、波斯菊、雏菊、勿忘草、向日葵、尤加利叶（主花、配花与叶材共 12 种）；
- 配色盘：12 种花头配色可选；
- 画布渲染：按花材元数据用 ArkUI 形状绘制绿色花茎、多瓣花头与花心，配叶成簇，底部为浅蓝灰花瓶造型；
- 添加花材：点击即插入画布，单束上限 20 枝；
- 选中花材后可拖拽调整位置；
- 删除选中花材、一键清空画布；
- 保存作品标题与花材布局，标题为空自动命名「未命名花束」。

### 作品管理
- 新建草稿作品；
- 作品库列表展示标题、花材数量、最近更新时间（按更新时间倒序）；
- 打开已有作品继续编辑；
- 作品重命名、删除；
- 本地持久化：应用关闭重启后作品数据可恢复。

### 异常与反馈
- 数量超限、作品/花材不存在等场景均有 Toast 提示；
- 坐标、缩放等越界输入由数据模型裁剪到合法区间；
- 本地数据 JSON 异常时回退为空列表，不崩溃。

## 二、技术栈

| 类别 | 技术 |
| --- | --- |
| 开发语言 | ArkTS（Stage 模型） |
| UI 框架 | ArkUI（@State、@Observed/@ObjectLink、自定义组件、ForEach） |
| 页面导航 | @ohos.router |
| 数据持久化 | @kit.ArkData Preferences |
| 工程构建 | DevEco Studio 5.0.13.240 / hvigor / ohpm |
| 兼容版本 | HarmonyOS 5.0.5（API 17） |

## 三、目录结构

```
FlowerArranger/
├── AppScope/                     # 应用全局配置与图标
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/    # 入口 Ability，初始化仓储单例
│       │   ├── model/            # 数据模型：花材、作品、花材目录
│       │   ├── store/           # Preferences 持久化封装
│       │   ├── repository/       # 仓储层：业务规则与增删改查
│       │   ├── components/         # 画布、节点、配色面板自定义组件
│       │   └── pages/            # Index 编辑工作台、Gallery 作品库
│       └── resources/            # 字符串、颜色、页面路由与媒体资源
├── docs/
│   └── 软件需求说明书.md
├── screenshots/                  # 运行截图
└── README.md
```

## 四、开发环境

- DevEco Studio：5.0.13.240
- HarmonyOS SDK：5.0.5（API 17）
- Node.js：v18.20.1（DevEco 内置）
- ohpm：5.0.19
- 设备：HarmonyOS 模拟器 / 鸿蒙真机（phone、tablet、2in1）

## 五、运行方式

1. 使用 DevEco Studio 打开本仓库根目录（含 `build-profile.json5` 的工程目录）；
2. 等待 ohpm 依赖同步与 hvigor 工程索引完成；
3. 在设备选择处启动 HarmonyOS 模拟器或连接真机；
4. 点击运行（Run），应用安装到设备后即可操作。

### 可复现的操作路径
1. 进入应用即新建一份草稿；
2. 在下方选择花材与配色，点击「添加花材」摆入画布；
3. 拖拽花材调整位置，选中后可删除或清空；
4. 点击「保存」写入本地；进入「打开作品库」可看到该作品；
5. 重启应用后进入作品库，此前保存的作品仍然存在。

## 六、运行截图

> 以下为 DevEco Studio 编译运行到 HarmonyOS 模拟器（API 17）后的真实运行截图，位于 `screenshots/` 目录。

| 编辑工作台 | 作品库 |
| --- | --- |
| ![编辑工作台](screenshots/index-editor.png) | ![作品库](screenshots/gallery-list.png) |

## 七、运行录屏

操作录屏见 `screenshots/demo-recording.mp4`，演示流程：进入作品库 → 打开作品进入编辑工作台 → 添加花材 → 保存作品 → 返回作品库查看已更新的作品记录。

## 八、个人信息

| 项目 | 内容 |
| --- | --- |
| 姓名 | 周田雨 |
| 学号 | 20240313202 |
| GitHub 账号 | zty-990 |
| 仓库地址 | https://github.com/zty-990/flower-arranger |
