# LunaTab 迁移与使用

迁移源为本机 `RonintestDem/entry/src/main/ets/third_party_tab`，保留原文件版权声明。汽水当前分支的首页使用原生 Tabs + 自定义 Row，因此本次不声称独立版本与汽水原版完全一致。

## 当前目录

```text
common/common_ui/
├── Index.ets                         # 公开导出
├── NOTICE.md / LICENSE               # 来源、修改与 Apache-2.0
└── src/main/ets/tabs/
    ├── RePickTabs.ets                # 业务统一入口
    └── luna/
        ├── components/              # LunaTabComponent、LunaTabBar、TabBarItem
        ├── models/                  # 条目、配置、Builder、预设
        └── datasources/             # LunaTabDataSource
```

保留原生 Tabs 和可选 Swiper 两种内核；移除音乐面板、拖拽实验。旧 SimpleLunaTab 配置对象里的 UI Builder 和 Function.bind 不适用于本项目，统一由 RePickTabs 替代。

## 修复点

| 问题 | 本次处理 |
| --- | --- |
| 合法正初始索引被归零 | 两层统一使用 basic.clampIndex；非法数字、空列表和越界明确处理 |
| 负索引删除最后一项、插入端点受限 | 所有修改验证整数及上下界；允许插入末尾和空列表 |
| 批量 push 只通知最后一项 | 每项新增通知，空 push 不产生错误通知 |
| 插入/删除给原有项换 ID | 已有 ID 保留，新项补 ID；列表内重复 ID 自动分配 |
| 更新只改标题，漏 extra | 同步更新扩展数据并通知 |
| 固定延时引发过期布局操作 | 移除所有 setTimeout，指示器随真实 onAreaChange 更新 |
| 默认读全屏宽度 | 使用页内容的实际容器宽度；宽度为零时不做比例计算 |
| 指示器禁用伸缩仍变宽 | 严格按 allowIndicatorWidthChange 执行 |
| 空触摸集合或取消滑动 | 先检查触摸集合，Up/Cancel 回到当前选中位置 |
| 固定底部 42vp、内容高度不清楚 | 移除业务边距，页区域通过 layoutWeight 占用剩余空间 |
| Swiper 插入前置项后页面 index 仍旧 | 通知移位项发生变化，构建键包含索引刷新参数 |
| 控制器 WeakMap 仍持有旧组件 | aboutToDisappear 主动解绑，防止长期存活控制器持有页面 |
| 动态 options 不生效，内容更新不刷新页面 | 配置交给内核更新，内容版本参与构建键 |
| 改标题丢 ID/extra、列表修改遗漏回调 | 复用同位置条目，按 ID+index 通知选择变化 |
| 程序删除误报点击、指示器等高反馈增高 | 点击与选择修改分离，独立测量内容高度 |
| Builder 包装发生递归 | RePickTabs 使用 @LocalBuilder 保持宿主上下文 |
| 音乐资源和全局上下文依赖 | 预设使用 common_ui 的浅深色资源，标题保留 ResourceStr 给 Text 解析 |

## 业务接入

```typescript
import { RePickTabs, RePickTabsController, RePickTabContent } from '@repick/common_ui';

@Component
struct CategoryTabs {
  private controller: RePickTabsController = new RePickTabsController();

  @LocalBuilder
  private categoryContent(param: RePickTabContent) {
    Text(param.item.title)
  }

  build() {
    RePickTabs({
      titles: ['洗护', '衣物', '其他'],
      initialIndex: 0,
      controller: this.controller,
      contentBuilder: this.categoryContent,
      onChange: (index: number) => {
        // 更新业务筛选条件；此处不重复调用 changeIndex。
      }
    })
  }
}
```

业务模块在 `oh-package.json5` 显式依赖 `@repick/common_ui`，不直接引用组件内部路径。动态操作使用 `changeIndex / push / insert / delete / setItems`；需要高级 TabBar 构建器时才使用底层 LunaTabComponent。

初始索引用于创建时选择；后续切页使用 controller。重要输入、列表滚动位置等状态由业务持有，不能依赖动态移位页始终不重建。

### 状态与回调契约

- `titles` 是父组件的数据输入：同位置改标题保留 ID/extra 与未修改页面，仅更新变化项；增减标题将旧索引限制在新列表范围内。它不负责按标题猜测商品身份，重排业务条目使用带 ID 的 controller.setItems。
- controller 操作当前组件的条目列表；不要同时用父组件不断覆盖 titles 和 controller 维护同一批动态条目。需要业务 ID 和 extra 时通过 controller.setItems 提交完整条目。
- `options` 支持父组件替换；动态样式使用新 RePickTabOptions 对象。内核也有 controller.setOptions。切换 Tabs/Swiper 时页面可能重建，重要状态留在业务 ViewModel。
- `onChange(index)` 在有效选中项或索引发生变化时派发，包括程序切页、滑动以及列表插入/删除/替换；同一项、同一索引不重复派发。同索引换成新 ID 会派发，原项改标题不派发。初始化和空列表不派发伪索引。
- `count()` 返回当前条目数量；空列表或组件尚未挂载时返回 0。不要用固定标题数量计算动态切页。
- 数据源复制条目记录后再分配 ID 和 index，不改写调用方条目；extra 保留引用，组件不尝试深拷贝业务对象。

原 Luna 命名导出保留供已有代码兼容；新业务优先使用 RePickTabs、RePickTabsController、RePickTabContent、RePickTabOptions。这些是同一实现的导出别名，没有新增包装层。

## 验证入口与范围

Debug：点击 DEV → 高级设置 → LunaTab。页面提供 Next、Add、Insert、Delete、Empty、Restore 和 Swiper 模式开关。

已在 BRA-AL00 真机通过原有 19 项交互回归，并追加动态配置、条目更新、标题改名、缩减及回调、空列表恢复、单分类切换模式七组检查。数据源十项检查通过；等高指示器连续六次切页高度稳定。Debug、Release 的构建与真机记录按各轮执行，详见复核说明。

尚未做平板/电脑窗口缩放、自定义左右 Builder、不同字体缩放和与原生 Tabs 的性能对比，不作“全面更快或更稳定”的结论。Release 隐藏入口并拒绝构建调试页面；本轮没有宣称整个 Debug 源码已被裁剪出包。
