struct GameState {
  player : Player
  mut player_state : PlayerState
  direction : Direction2
  mut score : Int
  result_box : @sprite.Text
  result_bg : @system.Entity
  score_box : @sprite.Text
  health_box : @sprite.Text
  cargo_box : @sprite.Text
  left_box : @sprite.Text
  intro_box : @sprite.Text
  mut specialStation_count: Int

  mut volume_on : Bool
  mut health : Int
  mut cargo: Int
  mut hurt_timer : Double
  mut last_player_x : Double
  mut posStaion_count : Int

  boxes : Array[Box]          // 存储所有 Box 的数组
  mut last_station_x : Double
  mut last_box : Int
  mut wait: Int
  mut leftstation: Int

  mut difficulty: Difficulty
}

const HEALTH:Int=100
const CARGO:Int=40

enum Direction2 {
  Left
  Right
} derive(Eq)

let player: Player = {
          entity: @system.Entity::new(),
          x: START_X,
          y: START_Y,
          vx: 0.0,
          vy: 0.0,
          width: 100.0,
          height: 100.0,
          score: 0,
          is_on_ground: true,
          charging: false,
          charge_time: 0.0
        }

let game_state : GameState = {
  player: player,
  player_state: PlayerState::Idle,
  score: 0,
  result_box: @sprite.Text::new("", font="64px ThaleahFat"),
  result_bg : @system.Entity::new(),
  score_box: @sprite.Text::new("0", font="30px ThaleahFat", color="#873B0E"),
  // score_box: @sprite.Text::new("Now: 0,", font="36px ThaleahFat", color="white"),
  health_box: @sprite.Text::new("0", font="30px ThaleahFat", color="#873B0E"),
  cargo_box: @sprite.Text::new("0", font="30px ThaleahFat", color="#873B0E"),
  left_box: @sprite.Text::new("4", font="30px ThaleahFat", color="#873B0E"),
  intro_box: @sprite.Text::new("商道通天下，双脚量山河，你自长安启程，踏上丝路寻踪之旅……", font="30px LiSu", color="#873B0E"),
  // intro_box: @sprite.Text::new("", font="30px LiSu", color="#873B0E"),
  specialStation_count: 0,

  direction: Direction2::Right,
  volume_on: true,
  health: 10,
  cargo: 3,
  hurt_timer: 0.0,
  last_player_x: player.x, 
  boxes: [],
  last_station_x: START_X,
  posStaion_count : 0,
  last_box: 0, 
  wait: 0, 
  leftstation: 4,
  difficulty: Easy
}

///|
enum GameResult {
  Win
  GameOver
}

///|
fn set_game_result(result : GameResult) -> Unit {
  // game_state.result_bg = @system.Entity::new()
  match result {
    GameResult::Win => {
      // game_state.result_box.content = "You Win!"
      game_state.result_box.color = "green"
      if game_state.volume_on {
        @audio.play_audio("sound/Won!.wav")
      }
      if game_state.difficulty is Easy {
        println("通关新手教程，进入Hard模式！")
        // game_state.health = HEALTH
        // game_state.cargo = CARGO
        game_state.result_box.content = "Win Easy Mode! enter Hard Mode!"
        game_state.difficulty = Difficulty::Hard
        add_resultbg_box(game_state.result_bg, 400, 1)
        // let s = game_state.score_box
        // let c = game_state.cargo_box
        // add_result_box(s, c)
      } else{
        game_state.result_box.content = "Win Hard Mode! \{game_state.cargo} CARGO LEFT!"
        println("通关Hard模式，你已经打败99%的参赛者！")
        game_state.difficulty = Difficulty::Easy
        add_resultbg_box(game_state.result_bg, 400, 2)
        add_result_box()
      }
    }
    GameResult::GameOver => {
      game_state.result_box.content = "Game Over! SORCE IS \{game_state.score}! Try Again!"
      game_state.result_box.color = "red"
      if game_state.volume_on {
        @audio.play_audio("sound/losetrumpet.mp3")
      }
      add_resultbg_box(game_state.result_bg, 400, 0)

      if game_state.difficulty is Easy {
        println("新手教程失败，再来一次！")
      } else{
        println("困难模式失败，再来一次！")
      }      
    }
  }
}

///|
fn set_score(score : Int) -> Unit {
  game_state.score = score
  // game_state.score_box.content = "score: " + game_state.score.to_string()
  game_state.score_box.content = game_state.score.to_string()
}

///|
fn update_health_display() -> Unit {
  // game_state.health_box.content = "HP: " + game_state.health.to_string()
  game_state.health_box.content = game_state.health.to_string()
}


fn update_cargo_display() -> Unit {
  // game_state.cargo_box.content = "Cargo Number: " + game_state.cargo.to_string()
  game_state.cargo_box.content = game_state.cargo.to_string()
}

fn update_leftstation_display() -> Unit {
  // game_state.cargo_box.content = "Cargo Number: " + game_state.cargo.to_string()
  game_state.left_box.content = game_state.leftstation.to_string()
}