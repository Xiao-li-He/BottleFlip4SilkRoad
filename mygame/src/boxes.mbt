// 定义箱子类型
enum BoxType {
  PostStation // 驿站
  SpecialStation // 特殊驿站
  Bandit      // 山贼
  Finish      // 终点
  Start       // 起点
}

// 描述一个箱子（平台）
struct Box {
  mut x: Double
  y: Double
  width: Double
  height: Double
  box_type: BoxType
  entity: @system.Entity
}

const BOX_WIDTH: Double = 100.0
const BOX_HEIGHT: Double = 116.0
const STATION_GAP: UInt = 400 // 驿站坐标间隔（不含箱子宽度）
const MIN_STATION_GAP: UInt = 100
// const BANDIT_MIN_DISTANCE_FROM_STATION: Double = 30.0
const EDGE_FALL_THRESHOLD: Double = 30.0 // 距离箱子边缘小于该值会摔倒

// 难度配置
enum Difficulty { 
  Easy
  Medium
  Hard 
}

fn difficulty_config(d: Difficulty) -> (Int, Int) {
  match d {
  Difficulty::Easy => (3, 1) // (3, 1) 驿站数量, 山贼数量
  Difficulty::Medium => (20, 5)
  Difficulty::Hard => (100, 40) // (100, 40)
  }
}

fn add_station(box: Box, pos : @math.Vec2D) -> Unit {
  let box_entity = box.entity
  let box_size = @math.Vec2D(BOX_WIDTH, BOX_HEIGHT) // 假设驿站图片大小是 32x32

  let box_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(box_size, "pic/station.png"),
    1,
  ) // z-index 5
  @sprite.sprites.set(box_entity, box_sprite)
  @position.positions.set(box_entity, pos)
  
  @collision.shapes.set(
    box_entity,
    Rect(size=box_size, offset=@math.Vec2D::zero()), // 碰撞箱与图片大小一致
  )
}

fn add_bandit(box: Box, pos : @math.Vec2D) -> Unit {
  let box_entity = box.entity
  let box_size = @math.Vec2D(BOX_WIDTH, BOX_HEIGHT) // 假设驿站图片大小是 32x32

  let box_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(box_size, "pic/bandit.png"),
    1,
  ) // z-index 5
  @sprite.sprites.set(box_entity, box_sprite)
  @position.positions.set(box_entity, pos)
  
  @collision.shapes.set(
    box_entity,
    Rect(size=box_size, offset=@math.Vec2D::zero()), // 碰撞箱与图片大小一致
  )
}

fn add_finish(box: Box, pos : @math.Vec2D) -> Unit {
  let box_entity = box.entity
  let box_size = @math.Vec2D(BOX_WIDTH, BOX_HEIGHT) // 假设驿站图片大小是 32x32

  let box_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(box_size, "pic/5_dunhuang.png"),
    1,
  ) // z-index 5
  @sprite.sprites.set(box_entity, box_sprite)
  @position.positions.set(box_entity, pos)
  
  @collision.shapes.set(
    box_entity,
    Rect(size=box_size, offset=@math.Vec2D::zero()), // 碰撞箱与图片大小一致
  )
}

let specialStation = ["pic/1_lanzhou.png", "pic/2_zhangye.png", "pic/3_jiuquan.png", "pic/4_guazhou.png", ]
let specialStation_intro = ["入金城（兰州），见黄河奔涌，方知固若金汤、河西咽喉之重", 
                            "抵甘州（张掖），观丹霞地貌，黑河润泽，不负塞上江南之名", 
                            "至肃州（酒泉），仰祁连山脉，访莫高窟，忆酒洌敬征人", 
                            "宿瓜州，品瓜甜如蜜，望远处，即度玉门关，胜利就在眼前", ]
// let mut specialStation_count: Int = 0

fn add_specialStation(path: String, box: Box, pos : @math.Vec2D) -> Unit {
  let box_entity = box.entity
  let box_size = @math.Vec2D(BOX_WIDTH, BOX_HEIGHT) // 假设驿站图片大小是 32x32

  let box_sprite = @sprite.Sprite::from_picture(
    @sprite.Picture::new(box_size, path),
    1,
  ) // z-index 5
  @sprite.sprites.set(box_entity, box_sprite)
  @position.positions.set(box_entity, pos)
  
  @collision.shapes.set(
    box_entity,
    Rect(size=box_size, offset=@math.Vec2D::zero()), // 碰撞箱与图片大小一致
  )
}

// 清理并生成关卡：驿站、山贼、终点
fn generate_level(d: Difficulty) -> Unit {
  // 清空原有箱子数据
  game_state.boxes.clear()
  println("初始化，箱子个数：\{game_state.boxes.length()}")
  let box_y = START_Y + 70
  let start_box: Box = { x: START_X, y: box_y, width: BOX_WIDTH, height: BOX_HEIGHT, box_type: BoxType::Start, entity: @system.Entity::new() }
  game_state.boxes.push(start_box)
  let (station_count, bandit_count) = difficulty_config(d)
  let mut x: Double = START_X // 起点
  // let prev_was_bandit: Bool = false
  let mut placed_bandits: Int = 0
  let station_indices: Array[Int] = []
  let rand = @random.Rand::new()  // 随机数似乎每次都一样？

  // 生成驿站
  for i=0; i<station_count; i=i+1 {
    let gap = rand.uint(limit=STATION_GAP) + MIN_STATION_GAP
    let new_x = x + gap.to_double()
    if (i%20==0) && (i!=0) {
      let station_box: Box = { x: new_x, y: box_y, width: BOX_WIDTH, height: BOX_HEIGHT, box_type: BoxType::SpecialStation, entity: @system.Entity::new()}
      game_state.boxes.push(station_box)
    } else {
      let station_box: Box = { x: new_x, y: box_y, width: BOX_WIDTH, height: BOX_HEIGHT, box_type: BoxType::PostStation, entity: @system.Entity::new()}
      game_state.boxes.push(station_box)
    }

    station_indices.push(game_state.boxes.length() - 1)
    x = BOX_WIDTH + new_x
    
  }


  // 在驿站之间布置山贼（注意：不连续出现、与驿站最少距离50）
  // 可选择的间隙数为 station_count - 1
  if station_count > 1 && bandit_count > 0 {
    let available_gaps: Array[Int] = []
    for g=0; g<station_count-1; g=g+1 { 
      available_gaps.push(g) 
    }
    // 随机打乱 available_gaps
    let shuffled_gaps = available_gaps.shuffle(rand=(_)=>{1})
    for idx in shuffled_gaps {
      if placed_bandits >= bandit_count { break }
      
      // 检查不连续性：不要选择与已有 bandit 相邻的 gap
      if gap_has_adjacent_bandit(idx, game_state.boxes) { continue }
      
      // 生成 bandit 在 gap idx（位于 station[idx] 与 station[idx+1] 之间）
      let left_station = game_state.boxes[ station_indices[idx] ]
      let right_station = game_state.boxes[ station_indices[idx+1] ]
      // 可用区间从 left_station.x + BOX_WIDTH + BANDIT_MIN_DISTANCE_FROM_STATION
      // 到 right_station.x - BANDIT_MIN_DISTANCE_FROM_STATION - BANDIT_WIDTH
      let min_x = left_station.x + BOX_WIDTH + EDGE_FALL_THRESHOLD + 10
      let max_x = right_station.x - EDGE_FALL_THRESHOLD - BOX_WIDTH - 10
      let b_gap = max_x - min_x
      if b_gap < 0 { continue } // 无法放置
      let bx = min_x + rand.uint(limit=b_gap.to_uint()).to_double()
      let bandit_box: Box = { x: bx, y: box_y, width: BOX_WIDTH, height: BOX_HEIGHT, box_type: BoxType::Bandit, entity: @system.Entity::new()}
      game_state.boxes.push(bandit_box)
      placed_bandits += 1
      }        
    }
    
  // 末尾附加终点（保证在最后一个驿站之后）
  let last_station_x = game_state.boxes[ station_indices[ station_indices.length() - 1 ] ].x
  let finish_x = last_station_x + BOX_WIDTH + MIN_STATION_GAP.to_double() + rand.uint(limit=STATION_GAP).to_double()
  let finish_box: Box = { x: finish_x, y: box_y, width: BOX_WIDTH, height: BOX_HEIGHT, box_type: BoxType::Finish, entity: @system.Entity::new()}
  game_state.boxes.push(finish_box)


  // 初始化玩家相关状态
  set_score(game_state.score)
  update_cargo_display()
  update_health_display()
  update_leftstation_display()
  // 记录上一个驿站索引（用于摔倒返回）
  game_state.last_station_x = START_X 

  game_state.boxes.sort_by((a, b) => a.x.compare(b.x))
  println("当前有\{game_state.boxes.length()}个箱子，分别是")
  // let mut specialStation_count: Int = 0
  for idx in game_state.boxes {
    println("box \{idx.box_type.outputBox()} in x: \{idx.x}, y: \{idx.y}")
    // 渲染箱子
    if idx.x < VIEWPORT_WIDTH {
      add_box(idx)
    }
  }
}

// trait OutputBox {
//   outputBox(Self) -> BoxType
// }
// 渲染箱子
fn add_box(b: Box) -> Unit {
  if b.box_type is Finish {
    add_finish(b, @math.Vec2D(b.x, b.y))
    println("更新了BOX \{b.box_type.outputBox()} 的位置。x: \{b.x}, y: \{b.y}")
  } else if b.box_type is Bandit {
    add_bandit(b, @math.Vec2D(b.x, b.y))
  } else if b.box_type is SpecialStation {
    add_specialStation(specialStation[game_state.specialStation_count], b,@math.Vec2D(b.x, b.y))
    if (b.x > 0 && b.x < VIEWPORT_WIDTH) {
      game_state.specialStation_count += 1
    }
  } else {
    add_station(b, @math.Vec2D(b.x, b.y))
  }
}


fn outputBox(self:BoxType) -> String {
  match self {
      BoxType::PostStation => "PostStation".to_string()
      BoxType::SpecialStation => "SpecialStation".to_string()
      BoxType::Bandit => "Bandit".to_string()
      BoxType::Finish => "Finish".to_string()
      BoxType::Start => "Start".to_string()
    }
}

fn gap_has_adjacent_bandit(gap_idx: Int, boxes: Array[Box]) -> Bool {
  // 简要检查：如果已有 bandit 的 x 位于相邻 gap，则返回 true
  // 由于 bandit 存放在 boxes 的后端，遍历 boxes 查找是否在 gap_idx 或相邻 gap 已有 bandit
  let left_station_x = boxes[gap_idx].x
  let right_station_x = boxes[gap_idx+1].x
  for b in boxes {
    if b.box_type is BoxType::Bandit {
    // bandit 在 left_station 和 right_station 之间视为该 gap
      if b.x > left_station_x && b.x < right_station_x { return true }
      // 检查左侧 gap
      if gap_idx > 0 {
      let l2 = boxes[gap_idx-1].x
      if b.x > l2 && b.x < left_station_x { return true }
      }
      // 检查右侧 gap
      // 注意：简化处理，防止连续
    }
  }
  return false
}

// 每帧检查与箱子的交互：应当在 player_state_system 中调用
fn boxes_interaction_system(dt: Double) -> Bool {
  // 玩家边界
  let player_left = game_state.player.x
  let player_right = player_left + game_state.player.width
  println("角色位置 x: (\{player_left}, \{player_right})")
  // println("预期箱子位置 x: (\{player_left-EDGE_FALL_THRESHOLD}, \{player_right+EDGE_FALL_THRESHOLD})")
  // 从上一次位置开始查找“脚下”的箱子
  let mut current_box_index = game_state.last_box+1
  let mut found_box = false
  let mut posStaion_count: Int = 0
  for i = current_box_index; i < game_state.boxes.length(); i = i + 1 {
    let b = game_state.boxes[i]
    if b.box_type is BoxType::Bandit {
      posStaion_count += 0
    } else {
      posStaion_count += 1
    }
    let box_left = b.x
    let box_right = b.x + b.width
    println("当前箱子 \{b.box_type.outputBox()} 位置 x: \{box_left}, \{box_right}")
    // 判定是否在当前箱子水平范围内（含阈值）
    if box_right+EDGE_FALL_THRESHOLD > player_right && box_left-EDGE_FALL_THRESHOLD < player_left {
      current_box_index = i
      found_box = true
      break
    }

    // 如果查找超过一定距离就退出（性能保护）
    if i - game_state.last_box > 4 { break }
  }

  // 没找到脚下箱子（可能掉下去了）
  if !found_box {
    game_state.health -= 1
    update_health_display()
    if game_state.health <= 0 || game_state.cargo <= 0 {  
      set_game_result(GameResult::GameOver)
      // generate_level(game_state.difficulty)
    }
    return false
  }

  // 取当前箱子
  let b = game_state.boxes[current_box_index]
  println(current_box_index)
  println(b.box_type.outputBox())
  // 按类型处理交互逻辑
  match b.box_type {
    BoxType::PostStation => {
      handle_station_land(posStaion_count, current_box_index)

    }
    BoxType::SpecialStation => {
      handle_specialstation_land(posStaion_count, current_box_index)

    }
    BoxType::Bandit => {
      handle_bandit_land(current_box_index)
      // current_box_index = game_state.last_box
    }
    BoxType::Finish => {
      handle_finish_land(posStaion_count, current_box_index)
      // game_state.last_box = current_box_index

    }
    BoxType::Start => ()
  }
  
  game_state.posStaion_count = posStaion_count
  // 更新 last_box（只要成功站上，就更新）
  game_state.last_box = current_box_index
  return true
}



fn handle_station_land(posStaion_count:Int, index: Int) -> Unit {
  // 只在第一次踏上该驿站增加分数，并记录为 last_station_x
  // 防止多次触发：检查一个临时标志（通过扩展 Box 增加 visited 字段）
  // 为简便，这里检测 score 增加与否可以依据 player.last_station_x
  let b = game_state.boxes[index]
  if game_state.last_station_x != b.x {
    game_state.score += 10
    set_score(game_state.score)
    game_state.last_station_x = b.x
    game_state.last_box = index
    game_state.leftstation -= posStaion_count
    update_leftstation_display()
  }
}

fn handle_bandit_land(index: Int) -> Unit {
  // 跳到山贼会货物-1
  // last_box会更新 也会减去
  // game_state.last_box = index
  if game_state.cargo > 0 {
    game_state.cargo -= 1
    update_cargo_display()
  }
  if game_state.cargo <= 0 || game_state.health <= 0 { set_game_result(GameResult::GameOver) }
}


fn handle_finish_land(posStaion_count:Int, index: Int) -> Unit {
  // 到达终点且货物与生命均大于0，则胜利
  // last_box会更新
  game_state.last_box = index
  game_state.score += 10
  set_score(game_state.score)
  game_state.leftstation -= posStaion_count
  update_leftstation_display()
  if game_state.cargo > 0 && game_state.health > 0 {
  set_game_result(GameResult::Win)
  } else {
  set_game_result(GameResult::GameOver)
  }
}

fn handle_specialstation_land(posStaion_count:Int, index: Int) -> Unit {
  // 展示标语 直至下一页
  let b = game_state.boxes[index]
  if game_state.last_station_x != b.x {
    game_state.score += 10
    set_score(game_state.score)
    game_state.last_station_x = b.x
    game_state.last_box = index
    game_state.leftstation -= posStaion_count
    update_leftstation_display()
    game_state.intro_box.content = specialStation_intro[game_state.specialStation_count-1]
    if game_state.volume_on {
        @audio.play_audio("sound/Won!.wav")
    }
    // game_state.intro_box.content = "抵金城，商路渐入佳境；见黄河奔涌，方知何为‘固若金汤’。"
  }
}