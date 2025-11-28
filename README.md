# 【2025MGPIC】跳一跳之丝路寻踪

游戏采用 MoonBit 编写，主要代码在 `mygame\src` 中，图片和音频素材在 `mygame\pic` 和 `mygame\sound` 中

selene-canvas 和 selene-core  是使用 MoonBit 编写的开源 2D 游戏引擎 [Selene](https://moonbit-community.github.io/selene/) 的核心代码

## 如何运行：

1. 克隆项目至本地

`git clone https://github.com/Xiao-li-He/BottleFlip4SilkRoad.git`

3. 进入游戏目录路径 

`cd BottleFlip4SilkRoad\mygame`

4. 构建游戏项目 

`moon build --target js`

5. 用浏览器打开 `mygame\index.html` 即可开始游戏

## 如何实现跨平台

使用 [Pake](https://github.com/tw93/Pake) 一键打包网页生成轻量桌面应用

