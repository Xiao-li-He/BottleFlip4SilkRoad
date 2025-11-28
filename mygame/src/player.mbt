const MAX_CHARGE_TIME: Double = 5.0     // 最大蓄力时间（秒）
const MIN_JUMP_VELOCITY_X: Double = 100 // 40.0   // 最小水平跳跃速度
const MAX_JUMP_VELOCITY_X: Double = 320 // 80.0  // 最大水平跳跃速度
const MAX_JUMP_VELOCITY_Y: Double = -200 //-100.0 // 固定向上速度（负值表示上升）
const MIN_JUMP_VELOCITY_Y: Double = -160 // -80.0 // 固定向上速度（负值表示上升）
const GRAVITY: Double = 200 // 40           // 重力加速度
const START_X: Double = 100.0
const START_Y: Double = 350.0
// const RECYCLE_X: Double = 100

struct Player {
  entity: @system.Entity        // 绑定到游戏中的实体对象
  mut x: Double
  mut y: Double
  mut vx: Double
  mut vy: Double
  width: Double
  height: Double
  mut score: Int
  mut is_on_ground: Bool
  mut charging: Bool          // 是否正在蓄力
  mut charge_time: Double     // 当前蓄力时间
}

enum PlayerState {
  Idle
  Hold
  Jump
  Fall
  Fight
} derive(Show)

let player_idle_animation : @sprite.Animation = @sprite.Animation::new(
  @sprite.frames_from_atlas(
    "pic/playeridle.png",
    1,
    width=90,
    height=102,
  ),
  loop_=true,
  fps=0,
)

let player_fall_animation : @sprite.Animation = @sprite.Animation::new(
  @sprite.frames_from_atlas(
    "pic/playerfall.png",
    1,
    width=game_state.player.width,
    height=game_state.player.height,
  ),
  loop_=true,
  fps=12,
)

let player_jump_animation : @sprite.Animation = @sprite.Animation::new(
  @sprite.frames_from_atlas(
    "pic/playerhold.png",
    1,
    width=90,
    height=102,
  ),
  loop_=true,
  fps=0,
)

let player_fight_animation : @sprite.Animation = @sprite.Animation::new(
  @sprite.frames_from_atlas(
    "pic/playerfight.png",
    1,
    width=100,
    height=100,
  ),
  loop_=true,
  fps=0,
)

// fn player_collision_system(_delta: Double) -> Unit {
fn add_player(pos : @math.Vec2D) -> Unit {
  let player_sprite = @sprite.Sprite::from_animation(player_idle_animation, 10)
  @sprite.sprites.set(game_state.player.entity, player_sprite)
  @velocity.velocities.set(game_state.player.entity, @math.Vec2D::zero())
  @position.positions.set(game_state.player.entity, pos)
  @collision.shapes.set(
    game_state.player.entity,
    Rect(size=@math.Vec2D(24.0, 32.0), offset=@math.Vec2D(4.0, 0.0)),
  )
  @camera.attach_entity(game_state.player.entity, @math.Vec2D(game_state.player.x, game_state.player.y))
  
}


fn try_again(dt: Double) -> Unit {
  // 如果游戏失败 等待1秒 刷新地图
  
  if game_state.result_box.content.has_prefix("Win Easy Mode!") ||
     game_state.result_box.content.has_prefix("Game Over!") {
    if forwait(180) {
      // game_state.player.x = START_X
      // game_state.player.y = START_Y
      // @position.positions.set(game_state.player.entity, @math.Vec2D(game_state.player.x, game_state.player.y))
      return
    } else {
      game_state.result_box.content = ""
      if game_state.difficulty is Easy {
        game_state.health = 10
        game_state.cargo = 3
        game_state.leftstation = 4
        game_state.specialStation_count = 0
      } else {
        game_state.health = HEALTH
        game_state.cargo = CARGO
        game_state.leftstation = 101
        game_state.specialStation_count = 0
      }      
      game_state.score = 0
      game_state.player.x = START_X
      game_state.player.y = START_Y
      @position.positions.set(game_state.player.entity, @math.Vec2D(game_state.player.x, game_state.player.y))
      game_state.player.is_on_ground = true
      game_state.last_player_x = player.x
      // game_state.boxes = []
      game_state.last_station_x = START_X
      game_state.last_box = 0
      // game_state.result_bg.destroy()
      for idx in game_state.boxes {
        idx.entity.destroy()
      }
      add_resultbg_box(game_state.result_bg, 2000, 0)
      generate_level(game_state.difficulty)
      add_health_box()
      add_cargo_box()
      add_score_box()
      add_leftstation_box()
    }
  }
}


fn player_state_system(dt: Double) -> Unit {

  let transform = match game_state.direction {
    Direction2::Left => @math.Transform::flip_x(32.0)
    Direction2::Right => @math.Transform::new()
  }
  // println("playing1")
  try_again(dt)
  // println("playing1")
  
  // println(game_state.player_state)

  match game_state.player_state {
    Idle => {
      @sprite.play_animation(game_state.player.entity, player_idle_animation, transform~)
      handle_input(dt)
      // boxes_interaction_system(dt)
      // println(VIEWPORT_WIDTH)
      // println(game_state.player.x)
      check_position_1(dt)
      // game_state.player_state = PlayerState::Hold
      if game_state.player.charging {
        game_state.player_state = PlayerState::Hold
      } 
      
      
    }

    Hold => {
      @sprite.play_animation(game_state.player.entity, player_idle_animation, transform~)
      handle_input(dt)
      // boxes_interaction_system(dt)

      if !player.charging {
        game_state.player_state = PlayerState::Jump
      }
      // println("Hold")
    }

    Jump => {
      // @sprite.play_animation(game_state.player, player_hold_animation, transform~)
      @sprite.play_animation(game_state.player.entity, player_jump_animation, transform~)
      // println("Before Jump \{game_state.player.x}, \{game_state.player.y}")
      // boxes_interaction_system(dt)

      let is_on_ground = update_player(dt)
        println(game_state.last_box)
      if game_state.volume_on {
        // @audio.play_audio("sound/jump.m4a")
      }
        // println(game_state.boxes[game_state.last_box].box_type.outputBox())

      // println("After Jump \{game_state.player.x}, \{game_state.player.y}")
      if is_on_ground {
        if !game_state.player.charging && game_state.player.is_on_ground {
          
          if game_state.boxes[game_state.last_box].box_type is Bandit {
            // 山贼上
            game_state.player_state = PlayerState::Fight
          } else {
            game_state.player_state = PlayerState::Idle
          }
        } else {
          game_state.player_state = PlayerState::Jump
        }                             
      } else {
        game_state.player_state = PlayerState::Fall
      }
      // println("player.charging && player.is_on_ground")
      
      // 松开空格后跳跃
      // if !player.charging && !player.is_on_ground {
      //   game_state.player_state = PlayerState::Fall
      // }
    }

    Fall => {
      // @sprite.play_animation(game_state.player, player_fall_animation, transform~)
      @sprite.play_animation(game_state.player.entity, player_fall_animation, transform~)
      if game_state.volume_on {
        @audio.play_audio("sound/miss.mp3")
      }
      check_position_2(dt)
      if player.is_on_ground {
        game_state.player_state = PlayerState::Idle
      } else {
        game_state.player_state = PlayerState::Fall
      }
    }

    Fight => {
      // @sprite.play_animation(game_state.player, player_fight_animation, transform~)
      @sprite.play_animation(game_state.player.entity, player_fight_animation, transform~)
      if game_state.volume_on {
        @audio.play_audio("sound/fight2s.mp3")
      }
      if forwait(80) {
        game_state.player_state = PlayerState::Fight
      } else {
        game_state.player.x = game_state.last_player_x
        game_state.last_box -= game_state.posStaion_count+1
        @position.positions.set(
          game_state.player.entity, 
          @math.Vec2D(game_state.player.x, game_state.player.y)
        )
        // println(game_state.boxes[game_state.last_box].box_type.outputBox())
        // game_state.last_box -= 1
        // println(game_state.boxes[game_state.last_box].box_type.outputBox())
        
        game_state.player_state = PlayerState::Idle
      }

    }
  }
  // 更新实际速度
  // game_state.player.vx = player.vx
  // game_state.player.vy = player.vy

  // @velocity.velocities[game_state.player] = @math.Vec2D(new_velocity_x, new_velocity_y)

  // 碰撞检测与交互
  // for box in game_state.boxes {
  //   let score_delta = handle_box_interaction(box)
  //   if score_delta != -1 {
  //     game_state.score += score_delta
  //     if box.box_type == BoxType::Finish {
  //       println("到达终点！")
  //     }
  //   }
  // }
}



fn handle_input(dt: Double ) -> Unit {
/// 跳跃蓄力
  // 1️⃣ 刚按下空格键 → 开始蓄力并启动计时
  if @inputs.is_just_pressed(Space) && game_state.player.is_on_ground {
    game_state.player.charging = true
    game_state.player.charge_time = 0.0
    println("开始蓄力")
    if game_state.volume_on {
      @audio.play_audio("sound/hold1s.mp3")
    }
    
  }

  // 2️⃣ 持续按压空格 → 按时间累计充能
  if @inputs.is_pressed(Space) && game_state.player.charging {
    // println("蓄力中……")
    game_state.player.charge_time += dt
    if game_state.player.charge_time > MAX_CHARGE_TIME {
      game_state.player.charge_time = MAX_CHARGE_TIME
      // println("超过最大蓄力时长 \{MAX_CHARGE_TIME} s")
    }
    if game_state.volume_on {
      @audio.play_audio("sound/hold1s.mp3")
    }
  }

  // 3️⃣ 松开空格键 → 停止计时并计算跳跃力
  if @inputs.is_released(Space) && game_state.player.charging {
    println("结束蓄力，已经蓄力 \{game_state.player.charge_time} s")
    let mut ratio = game_state.player.charge_time 
    if game_state.player.charge_time > MAX_CHARGE_TIME {
       ratio = MAX_CHARGE_TIME
    }
    let jump_vx = MIN_JUMP_VELOCITY_X + (MAX_JUMP_VELOCITY_X - MIN_JUMP_VELOCITY_X) * ratio
    let jump_vy = MIN_JUMP_VELOCITY_Y + (MAX_JUMP_VELOCITY_Y - MIN_JUMP_VELOCITY_Y) * ratio
    game_state.player.vx = jump_vx
    game_state.player.vy = jump_vy
    game_state.player.is_on_ground = false
    game_state.player.charging = false
    game_state.player.charge_time = 0.0
    println("起跳！水平速度 = \{jump_vx}, 垂直速度 = \{game_state.player.vy}")
    if game_state.volume_on {
      @audio.play_audio("sound/jump1s.mp3")
    }
  }
}

const GROUND_Y: Double = START_Y // 地面高度
fn update_player(dt: Double) -> Bool {
  // 如果玩家在空中，则应用物理更新
  if !game_state.player.is_on_ground {

    // 位置更新
    game_state.player.x += game_state.player.vx * dt
    game_state.player.y += game_state.player.vy * dt

    // 重力作用
    game_state.player.vy += GRAVITY * dt

    // 落地检测
    if game_state.player.y >= GROUND_Y { // 越往下越y越大
      let is_on_ground = boxes_interaction_system(dt)
      // 
      if is_on_ground {
        game_state.player.y = GROUND_Y
        game_state.player.vy = 0.0
        game_state.player.vx = 0.0
        game_state.player.is_on_ground = true
        if game_state.boxes[game_state.last_box].box_type is PostStation || game_state.boxes[game_state.last_box].box_type is SpecialStation {
          game_state.last_player_x = game_state.player.x
        }        
        println("玩家在箱子上")
      } else {
        // Fall
        println("玩家摔落")
        return false
      }
      
      
      // 检测是否在箱子上
    }

    // 更新渲染位置
    @position.positions.set(
      game_state.player.entity, 
      @math.Vec2D(game_state.player.x, game_state.player.y)
    )
  }
  return true
}

fn forwait(waittime:Int) -> Bool {
  if game_state.wait < waittime {
      game_state.wait += 1
      return true
    }
    game_state.wait = 0
    return false
}

fn check_position_1(dt: Double) -> Unit {
  // 角色在驿站上
  let b = game_state.boxes[game_state.last_box]
  let mut b_next = b
  
  if game_state.last_box+1 < game_state.boxes.length() {
    b_next = game_state.boxes[game_state.last_box+1] 
  }
  
  if (b_next.x + BOX_WIDTH > VIEWPORT_WIDTH) || (b_next.box_type is Bandit && b_next.x + BOX_WIDTH + START_X > VIEWPORT_WIDTH) {
    if forwait(60) {
      return
    }
    let delta = b.x - START_X 
    for j=0; j<game_state.boxes.length(); j=j+1 {
      game_state.boxes[j].x -= delta
      if game_state.boxes[j].x < VIEWPORT_WIDTH {
        // add_box(game_state.boxes[j])
      }
    }

    println("当前有\{game_state.boxes.length()}个箱子，分别是")
    
    for idx in game_state.boxes {
      println("box \{idx.box_type.outputBox()} in x: \{idx.x}, y: \{idx.y}")
      // 渲染箱子
      if idx.x < VIEWPORT_WIDTH {
        add_box(idx)
      }
    }
    game_state.intro_box.content = ""

    let delta = game_state.player.x - START_X
    game_state.player.x -= delta
    game_state.last_player_x = game_state.player.x
    @position.positions.set(
      game_state.player.entity, 
      @math.Vec2D(game_state.player.x, game_state.player.y)
    )
  }



  // if game_state.player.x > VIEWPORT_WIDTH - START_X && game_state.player.x < VIEWPORT_WIDTH - 10{
  //   // recycle_boxes_if_needed(game_state.last_box)
  //   game_state.player.x += 1
  //   // 更新渲染位置
    
  // } else if game_state.player.x > VIEWPORT_WIDTH - 10 {
  //   game_state.player.x = START_X
  //   // recycle_boxes_if_needed(game_state.last_box)
  //   // 更新渲染位置
  //   @position.positions.set(
  //     game_state.player.entity, 
  //     @math.Vec2D(game_state.player.x, game_state.player.y)
  //   )
  // }
}

fn check_position_2(dt: Double) -> Unit {
  // for box in game_state.boxes[game_state.last_box+1:game_state.last_box+3] {
  //   let box_left=box.x
  //   // let box_right = box.x+BOX_WIDTH
  //   if game_state.player.x+game_state.player.width < box_left {
  //     game_state.player.vx = -game_state.player.vx
  //     break
  //   } 
  // }

  // 如果玩家在空中，则应用物理更新
  game_state.player.x += game_state.player.vx * dt
  game_state.player.y += game_state.player.vy * dt
  

  // 重力作用
  game_state.player.vy += GRAVITY * dt

  // 落地检测
  if game_state.player.y >= GROUND_Y+150 { // 越往下越y越大
    game_state.player.is_on_ground = true
    game_state.player.y = GROUND_Y
    game_state.player.vy = 0.0
    game_state.player.vx = 0.0
    respawn_to_last_station()
    println("玩家回到箱子上")
  }
    // 更新渲染位置
  @position.positions.set(
    game_state.player.entity, 
    @math.Vec2D(game_state.player.x, game_state.player.y)
  )
}

fn respawn_to_last_station() -> Unit {
  // 回到上一次记录的驿站 x
  game_state.player.x = game_state.last_player_x
  game_state.player.vx = 0.0
  game_state.player.vy = 0.0
  game_state.player.is_on_ground = true
}