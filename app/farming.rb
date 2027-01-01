require('app/farming_cal.rb')
require('app/farming_env.rb')
require('app/farming_prototypes.rb')
require('app/farming_plants.rb')

module Main
  def init args
    args.state.window = {x:0, y:0, w:1280, h:720}
    args.outputs[:scene].w = 1280
    args.outputs[:scene].h = 720
  end

  # Farming Game?
  # Sprites, Tiles, map
  # Crop-growing - Corn, Wheat, Beans, Fruits?
  # Non-food crops - Flowers (Bees, Trade),
  # Some tracking mechanic?
  # Other sources of stuff?
  # Hunting - Rabbits, Deer, Birds
  # Fishing - Fish.  A few types
  # Trading - Stuff and things
  # Foraging - Berries, Wild veggies, Honey, Wild fruits
  # Trees - Fruits, Nuts, Wood, Beehives (Honey)
  # Beehives (recurring honey)


  # Map: grid + Render-Target
  # World-size = 9 screens, or 96 x 54 tiles
  # Tile-size: 40x40 = 32 x 18 tile View
  # View: Window on the RT


  # Starting to think about the actual farm simulation
  # What do crops need?
  # Prepared Soil
  # Planted
  # Watered
  # Correct sun
  # Time
  # Harvest

  # Cycles
  # Year/Seasons
  # Month/Moon
  # Day
  # Weather
  # Temperature
    # Each hour, increase or decrease based on sunlight and season?
    # Weather events cause temperature boosts or dips
  # Plant growth Cycles
  # Player Hunger
  # Player Energy
  # Actually, should there be 1 Energy type?
  # We could have Focus/Mental Energy for learning Stuff
  # And Energy/Tiredness for Doing stuff.


  def init_world args
    args.state.time_scale = 1

    args.state.calendar = {
      year: 1,
      season: :spring,
      day: 1,
      hour: 0,
      minute: 0,

      moon_day: 0,
      displayed_moon_day: 0,

      total_minutes: 0,
    }

    args.state.daily_events = [
      [{
        title: "New Year's Day",
        weather: {},
        actions: {:solstice_star, :fireworks},
       },
      ],
    ]

    args.state.weather = {
      type: :clear,
      cloud_cover: 0.0,
      temperature_modifier: 0.0,
      sunlight_modifier: 1.0,
      wind_modifier: 0.0
    }

    args.state.environment = {
      sunlight: 0.8,
      sunlight_max: 1.0,
      temperature: 22,
      temperature_high: 25,
      humidity: 0.5,
      wind: 0.0,
    }

    args.state.world_map = Array.new(54) do
      Array.new(96) do
        T = TERRAIN.keys.sample()
        {
          terrain: T,
          sprite: TERRAIN[T].sprite,
          plant_id: nil,
          tree_id: nil,
          building_id: nil,
          pickups: [],
          water: 50,
          fertility: 100
        }
      end
    end

    args.state.plants = {}
    args.state.trees = {}
    args.state.buildings = {}
  end

  def update_trees args
    args.state.trees.each do |id, tree|
      tile = args.state.world_map[tree.y][tree.x]
      update_tree(tree, args.state.environment, tile)
    end
  end

  def update_tree tree, environment, tile
    if tree.health <= 0
      return
    end

    # Check for Changes
    # Age
    tree.age += 1

    # Fruit
      # Perhaps fruit needs to know season.
      # OR perhaps certain seasons have fruit_growth_rate
      # Or just spawn new every day.
      # Fruit % chance, increase fruit unless at max_fruit.

    # Growth (Size, Wood qty, etc)
    tree.growth += tree.growth_rate
    # Calculate Growth Stage and wood quantity

  end

  def update_world args
    calendar = args.state.calendar
    intervals = update_calendar(calendar)
    update_moon_sprite(calendar)

    if intervals.include?(:hour)
      # Update hourly
      # puts "Hour @ #{args.state.calendar}"
      # update_weather(args)
      update_environment(args)
      update_plants(args)
    end

    if intervals.include?(:day)
      # Update Daily
      # puts "Day @ #{args.state.calendar}"
      update_trees(args)
      # update_animals(args)
      # update_buildings(args)
    end
  end

  def update_render_target args
    args.state.world_map.each_with_index do |row, y|
      row.each_with_index do |tile, x|
        args.outputs[:scene].primitives << {x:x*40, y:680 - y*40, w:40, h:40,
                                            path:tile.sprite}.sprite!
      end
    end
  end

  def render args
    args.outputs.primitives << {x:0, y:0, w:1280, h:720, r:128, g:128, b:128}.solid!
    args.outputs << {x:0, y:0, w:1040, h:720,
                     target_x: args.state.window.x,
                     target_y: args.state.window.y,
                     target_w: args.state.window.w - 240,
                     target_h: args.state.window.h,
                     path: :scene}
    render_cal(args)
    render_env(args)
  end

  def tick args
    if args.state.tick_count == 0
      init(args)
      init_world(args)
    end

    update_world(args)
    update_render_target (args)

    render(args)
  end
end
