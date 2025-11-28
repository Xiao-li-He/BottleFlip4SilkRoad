///|
fn generate_map() -> Unit {
  let world_width = VIEWPORT_WIDTH
  let world_height = VIEWPORT_HEIGHT
  @camera.set_limits(top=0.0, bottom=world_height, left=0.0, right=world_width)
  add_background(@math.Vec2D(world_width, world_height))
  add_player(@math.Vec2D(game_state.player.x, game_state.player.y)) // 从左往右 从上往下
  // add_station(@math.Vec2D(300, 250)) // 从左往右 从上往下
  // add_station(@math.Vec2D(500, 250)) // 从左往右 从上往下
  @camera.set_follow_x(true)
  @camera.set_follow_y(false)
}

///|
fn add_background(size : @math.Vec2D) -> Unit {
  let background = @system.Entity::new()
  let background_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(size, "pic/backgroundwiths.png", repeat=Repeat),
    0,
  )
  @sprite.sprites.set(background, background_sprite)
  @position.positions.set(background, @math.Vec2D(0, 0))
}
