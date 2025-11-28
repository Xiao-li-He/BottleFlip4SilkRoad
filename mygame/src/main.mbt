const ZOOM : Double = 1.0
const VIEWPORT_WIDTH : Double = 1280.0
const VIEWPORT_HEIGHT : Double = 600.0
const REAL_VIEWPORT_WIDTH : Double = VIEWPORT_WIDTH * ZOOM
const REAL_VIEWPORT_HEIGHT : Double = VIEWPORT_HEIGHT * ZOOM

///|
fn main {
  @system.App::new()  // 1. 创建一个新的应用实例
  .with_canvas_width(REAL_VIEWPORT_WIDTH) // 2. 设置画布（窗口）的实际宽度
  .with_canvas_height(REAL_VIEWPORT_HEIGHT) // 3. 设置画布（窗口）的实际高度
  .with_image_smooth(false) // 3. 关闭图像平滑，这对于像素游戏至关重要，能保持像素的清晰锐利（待定
  .with_zoom(ZOOM)  // 5. 设置游戏内部的缩放级别
  .with_fps(60) // 6. 设置游戏的目标帧率为每秒 60 帧
  .add_plugin(@plugins.default_plugin)  // 7. 添加默认插件集，通常包含渲染、输入、窗口管理等基础功能
  // .add_plugin(@plugins.debug_plugin)  // 8. 添加调试插件，用于在开发时显示碰撞箱、性能数据等
  .add_system(game_start, schedule=Startup) // 9. 添加一个只在游戏启动时运行一次的系统
  .add_system(player_state_system)
  .add_system(@camera.camera_system)
  // .add_system(update)  // 10. 添加处理玩家状态的系统（每帧运行）
  // .add_system(player_collision_system)  // 11. 添加处理玩家碰撞的系统（每帧运行）
  .run()
  // inspect(@camera.get_position(), content="Camera Pos:")
}


///|
fn game_start(_delta : Double) -> Unit {
  generate_map()
  // player = add_player(@math.Vec2D(100.0, 250.0))
  // add_result_box()
  add_score_box()
  add_intro_box()
  // add_pass_box()
  add_health_box()
  add_cargo_box()
  add_leftstation_box()
  add_volume_button()
  generate_level(Difficulty::Easy)
  // add_resultbg_box(2)

}



