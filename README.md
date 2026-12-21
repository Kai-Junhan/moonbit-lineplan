# LinePlan · 沿线服务站选址

给定一条走廊上按里程排列的需求点，计算最少站数、最小可行半径，或在指定站数和半径下最小化加权总距离。核心为纯 MoonBit，无第三方运行时依赖。

## 安装与运行

在已有 MoonBit 模块中执行 `moon add Kai-Junhan/lineplan@0.1.0`，然后在调用方的 `moon.pkg` 中添加导入。

```moonbit
import {
  "Kai-Junhan/lineplan",
}
```

在 `fn main` 中调用 `println((try! @lineplan.min_stations([0, 2, 4], [3, 3, 3], 5, 4)).unwrap())`，结果为 3。每个点的需求都为 3，任意两个点合并都会超过单站容量 5。

[项目源码和完整示例](https://github.com/Kai-Junhan/moonbit-lineplan) 使用 MoonBit 编译器 `1.0.0-rc1+3c0520448` 和 Node.js 24。取得源码后，在包含 moon.mod 的目录执行

```sh
moon fmt --check
moon check --target js
moon build --target js
moon run cmd/demo --target js
moon test --target js
moon test --target wasm-gc
```

示例依次输出最少站数 3、最小半径 4、总成本分别为 8 和 42 的两份 JSON 方案，以及 infeasible。Int64 成本以十进制字符串表示。使用本地源代码时可直接修改 cmd/demo/main.mbt 的参数重跑。库的导入路径为 `Kai-Junhan/lineplan`。

## 接口与约束

| API | 返回 |
| --- | --- |
| min_stations(x, w, capacity, radius) | 最少站数 |
| min_radius(x, w, k, capacity) | 恰好 k 站时的最小整数半径 |
| solve(x, w, k, capacity, radius) | 最小成本方案，含各段起止下标、站址、负载和分段成本 |

位置 x 为 0 到 1,000,000 之间严格递增的整数，点数 1 到 2,000。w 为正整数需求，总量上限十亿。单站容量为正整数，半径为非负整数。指定站数时 k 为 1 到 min(100, 点数)。计数接口可返回超过 100 的结果。输入错误抛出 PlanError，合法约束无解返回 None。

每站服务一段连续的非空需求，下标从零开始，两端包含。每个点的需求整批分配。站址可以选沿线任意整数位置。距离按里程差的绝对值计算，单位须一致。模型假设同一负载既占用容量，也决定距离权重。实际部署前须另行核查可建位置、道路绕行和施工约束。

## 求解方法

给定一段，只有负载不超容量且首尾跨度不超过两倍半径才可行。可选站址区间为 [末点减半径，首点加半径]。加权绝对距离的斜率在加权中位数处由非正变为非负，将较小的加权中位数限制在这个区间即可得到最优站址。

固定左端，右端向右扩展时，中位数和最优站址均单调不减。两个游标配合负载和加权坐标的前缀和计算成本。令 D[j,b] 为前 b 个点分 j 段的最小成本。枚举末段 [a,b)，用 D[j-1,a] 加上末段成本更新并保存切分点。等成本优先较早的末段起点。时间 O(k n²)，空间 O(k n)。成本最多为 10¹⁵，使用 Int64。

最少站数每次取最长可行前缀。任一可行段缩短后仍然可行，因此延长第一段只会缩短后续任务，归纳得最小站数。耗时 O(n)。增加半径不会增加最少站数，且可行段可继续拆分到 k 段，因此二分半径加贪心判定可求最小半径。

## 验证与许可

plan_wbtest.mbt 枚举小规模切分和整数站址，与求解器比较总成本并重新核算每段。limits_wbtest.mbt 另验最少站数、最小半径和 2,000 点样本。测试数据均为构造样例。算法由通用动态规划、加权中位数和贪心原理独立实现，开发与文档使用 AI 辅助。采用 [Apache-2.0](LICENSE)。

