# LunaTab 来源

迁移源：本地 `RonintestDem/entry/src/main/ets/third_party_tab`，仅迁移 components、models、datasources；不迁入 dragTest 及音乐业务。

源文件内的 Huawei Copyright (C) 2022 与 Apache-2.0 声明已保留。不能仅凭 Luna 命名认定与汽水原版完全一致。

RePick 修改：主题资源解耦，初始索引和动态操作校验，稳定条目标识、批量通知、取消触摸处理，按容器宽度联动，移除固定延时同步，退出时解除控制器绑定，以及 RePickTabs 业务入口封装。

原 SimpleLunaTab 的配置对象存放 UI Builder、Function.bind 和宿主根 Index 依赖不符合本项目的 ArkTS 构建要求，因此由直接传递 @BuilderParam 的 RePickTabs 替代，未保留第二套包装。
