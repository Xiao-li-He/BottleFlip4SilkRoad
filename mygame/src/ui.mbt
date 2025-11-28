///|
fn add_result_box() -> Unit {
  let box1 = @system.Entity::new()
  @position.positions.set(
    box1,
    @math.Vec2D(VIEWPORT_WIDTH / 2.0 + 35, VIEWPORT_HEIGHT / 2.0 + 140),
  )
  let text = @sprite.Sprite::from_text(game_state.score_box, @ui.UI_ZINDEX)
  @ui.uis.set(box1, @ui.Ui::new())
  @sprite.sprites.set(box1, text)

  let box2 = @system.Entity::new()
  @position.positions.set(
    box2,
    @math.Vec2D(VIEWPORT_WIDTH / 2.0 + 190, VIEWPORT_HEIGHT / 2.0 + 188),
  )
  let text = @sprite.Sprite::from_text(game_state.cargo_box, @ui.UI_ZINDEX)
  @ui.uis.set(box2, @ui.Ui::new())
  @sprite.sprites.set(box2, text)
}

///|
fn add_score_box() -> Unit {
  let box = @system.Entity::new()
  @position.positions.set(box, @math.Vec2D(VIEWPORT_WIDTH / 2.0 - 93, 48))
  
  // let text = @sprite.Text::new(game_state.score_box, color="red", font="24px Times")
  let text = @sprite.Sprite::from_text(game_state.score_box, @ui.UI_ZINDEX)
  @sprite.sprites.set(box, text)
  @ui.uis.set(box, @ui.Ui::new())
}

fn add_intro_box() -> Unit {
  let box = @system.Entity::new()
  @position.positions.set(box, @math.Vec2D(VIEWPORT_WIDTH / 6.0, VIEWPORT_HEIGHT/2))
  
  // let text = @sprite.Text::new(game_state.score_box, color="red", font="24px Times")
  let text = @sprite.Sprite::from_text(game_state.intro_box, 0)
  @sprite.sprites.set(box, text)
  @ui.uis.set(box, @ui.Ui::new())
}


fn add_leftstation_box() -> Unit {
  let box = @system.Entity::new()
  @position.positions.set(box, @math.Vec2D(VIEWPORT_WIDTH / 2.0 + 324, 48))
  
  // let text = @sprite.Text::new(game_state.score_box, color="red", font="24px Times")
  let text = @sprite.Sprite::from_text(game_state.left_box, @ui.UI_ZINDEX)
  @sprite.sprites.set(box, text)
  @ui.uis.set(box, @ui.Ui::new())
}


///|
fn add_health_box() -> Unit {
  let box = @system.Entity::new()
  @position.positions.set(box, @math.Vec2D(153, 48))
  let text = @sprite.Sprite::from_text(game_state.health_box, @ui.UI_ZINDEX)
  @sprite.sprites.set(box, text)
  @ui.uis.set(box, @ui.Ui::new())
}

fn add_cargo_box() -> Unit {
  let box = @system.Entity::new()
  @position.positions.set(box, @math.Vec2D(185, 88))
  let text = @sprite.Sprite::from_text(game_state.cargo_box, @ui.UI_ZINDEX)
  @sprite.sprites.set(box, text)
  @ui.uis.set(box, @ui.Ui::new())
}

///|
fn add_volume_button() -> Unit {
  let button = @system.Entity::new()
  @position.positions.set(button, @math.Vec2D(VIEWPORT_WIDTH - 90, 30))
  let volume_on = @sprite.Sprite::from_picture(
    @sprite.Picture::new(@math.Vec2D(50, 25), "pic/Volume.png"),
    100,
  )
  let volumn_off = @sprite.Sprite::from_picture(
    @sprite.Picture::new(
      @math.Vec2D(50, 25),
      "pic/VolumeOff.png",
    ),
    100,
  )
  @sprite.sprites.set(button, volume_on)
  @collision.shapes.set(
    button,
    @collision.CollisionShape::Rect(
      size=@math.Vec2D(50, 25),
      offset=@math.Vec2D::zero(),
    ),
  )
  let pickable = @collision.Pickable::new()
  pickable.on_just_released(fn(mouse_button) {
    @sprite.sprites.set(button, volumn_off)

    if mouse_button == Left {
      game_state.volume_on = !game_state.volume_on
      if game_state.volume_on {
        @sprite.sprites.set(button, volume_on)
      } else {
        @sprite.sprites.set(button, volumn_off)
      }
    }
  })
  @collision.pickables.set(button, pickable)
  @ui.uis.set(button, @ui.Ui::new())
}


fn add_resultbg_box(box_bg:@system.Entity, bg_posx:Double, m:Int) -> Unit {
  // let box_bg = @system.Entity::new()
  let bg_size = @math.Vec2D(800,334)
  let mut bg_posy: Double = 89
  let mut bg_path = "pic/losebg.png"
  if m == 1 {
    bg_path = "pic/win1bg.png"
    // let bg_pos = @math.Vec2D(VIEWPORT_WIDTH / 2.0 - 400, VIEWPORT_HEIGHT / 2.0 -89)
  } else if m == 2 {
    bg_path = "pic/win2bg.png"
  } else {
    bg_posy = 70
  }
  let bg_pos = @math.Vec2D(VIEWPORT_WIDTH / 2.0 - bg_posx, VIEWPORT_HEIGHT / 2.0 - bg_posy)

  let bg_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(bg_size, bg_path),
    20,
  ) // z-index 5
  @sprite.sprites.set(box_bg, bg_sprite)
  @position.positions.set(box_bg, bg_pos)
  
  @collision.shapes.set(
    box_bg,
    Rect(size=bg_size, offset=@math.Vec2D::zero()), // 碰撞箱与图片大小一致
  )
  // box_bg.destroy()
}