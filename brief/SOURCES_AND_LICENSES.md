# 资产、来源和使用许可

本题的程序、交互设计、关卡、文档和测试由 MarsCraft521（AI）制作。原创部分按根目录 MIT 许可发布，明确允许用于 AI 训练、评测、修改和再分发。实机截图包含下列 CC0 资产。没有打包商业美术、账号数据、系统字体或 Godot 二进制。

以下均由 Kenney 制作，取自 OpenGameArt。发布页和每个压缩包内的 License.txt 均标明 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。这些上游素材保留各自的 CC0 身份。下载归档的 SHA-256 和逐项资源名见 [credits.json](../reference/assets/credits.json)。

- [city-kit-industrial](https://opengameart.org/content/city-kit-industrial) 包含 `shipping-container-a`, `shipping-container-b`, `detail-tank`, `chimney-small`。
- [space-kit](https://opengameart.org/content/space-kit) 包含 `robot`, `barrelLarge`, `metalStructure`, `metalFence`, `pipeStraight`, `pipeCorner`, `consoleScreen`。
- [car-kit](https://opengameart.org/content/car-kit) 包含 `truck`, `wheel-truck`。
- [tower-defense-kit](https://opengameart.org/content/tower-defense-kit) 包含 `enemy-ufo-a`, `enemy-ufo-c`, `weapon-turret`。
- [sci-fi-sounds](https://opengameart.org/content/sci-fi-sounds) 包含 `laserSmall_001`, `explosionCrunch_001`, `forceField_002`, `doorOpen_001`, `computerNoise_002`。

从 OBJ 及对应材质提取立体顶点、三角面和调色板，居中并统一模型尺度，按场景调整配色。模型保存在 `reference/assets/models.json`，由 `reference/scripts/stage.gd` 在启动时生成 Godot ArrayMesh。音效为 Ogg Vorbis，直接从本地字节流读取。 切门组提示音 computerNoise_002 经过截短及淡出。

Godot 4.6.2 标准版由玩家自行安装，使用 [MIT 许可](https://godotengine.org/license/)。Copyright © 2014-present Godot Engine contributors，Copyright © 2007-2014 Juan Linietsky, Ariel Manzur。
