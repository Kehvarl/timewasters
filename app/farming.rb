require('app/farming_cal.rb')
require('app/farming_env.rb')

module Main

  PLANTS = {
    corn: {
      growth_stages: 5,
      stage_sprites: [
        'sprites/square/green.png',
        'sprites/square/green.png',
        'sprites/square/red.png',
        'sprites/square/orange.png',
        'sprites/square/yellow.png'
      ],
      growth_rate: 1.0,
      water_consumption: 0.5,
      min_temperature: 10,
      max_temperature: 35
    },
    wheat: {
      growth_stages: 5,
      stage_sprites: [
        'sprites/circle/green.png',
        'sprites/circle/green.png',
        'sprites/circle/red.png',
        'sprites/circle/orange.png',
        'sprites/circle/yellow.png'
      ],
      growth_rate: 1.0,
      water_consumption: 0.25,
      min_temperature: 5,
      max_temperature: 40
    },
    strawberry: {
      growth_stages: 3,
      stage_sprites: [
        'sprites/hexagon/green.png',
        'sprites/hexagon/indigo.png',
        'sprites/hexagon/red.png'
      ],
      growth_rate: 0.5,
      water_consumption: 1,
      min_temperature: 10,
      max_temperature: 35
    },
  }

  def init args
    args.state.window = {x:0, y:0, w:1280, h:720}
    args.outputs[:scene].w = 1280
    args.outputs[:scene].h = 720
  end

  # Farming Game?
  # Sprites, Tiles, map
  # Crop-growing - Corn, Wheat, Beans, Fruits?
  # Non-food crops - Flowers (Bees, Trade),
  # Some traking mechanic?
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
  # PRepared Soil
  # Planted
  # Watered
  # Correct sun
  # Time
  # Harvest

  # Cycles
  # Year/Seasons
  # Month/Moon?
  # Day
  # Weather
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

    args.state.weather = {

    }

    args.state.environment = {
      sunlight: 0.8,
      sunlight_max: 1.0,
      temperature: 22,
      temperature_high: 25
    }

    args.state.world_map = Array.new(54) do
      Array.new(96) do
        {
          terrain: :grass,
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

  def make_plant x, y, type=:corn
    prototype = PLANTS[type]

    if not prototype
      return nil
    end

    {
      x: x,
      y: y,
      type: type,
      planted_day: 0,
      growth: 0,
      health: 100
    }
  end

  def tree_prototype
    {
      type: :oak,
      age: 120,
      health: 100,
      fruit: nil,
      wood: 80
    }
  end

  def building_prototype
    {
      type: :barn,
      x: 20,
      y: 15,
      w: 4,
      h: 3,
      condition: 100
    }
  end

  def update_plants args
    args.state.plants.each do |id, plant|
      tile = world_map[plant.y][plant.x]
      update_plant(plant, args.state.environment, tile)
    end
  end

  def update_plant plant, environment, tile
    prototype = PLANTS[plant.type]

    if plant.health <= 0
      return
    end

    if not environment.temperature_high.between?(prototype.min_temperature, prototype.max_temperature)
      return
    end

    if tile.water <= 0
      return
    end

    if tile.fertility <= 0
      return
    end

    growth = prototype.growth_rate

    growth *= environment.sunlight_max
    growth *= tile.fertility / 100.0

    plant.growth += growth
    tile.water -= prototype.water_consumption
  end

  def update_trees args
    args.state.trees.each do |id, tree|
      tile = world_map[tree.y][tree.x]
      update_tree(tree, args.state.environment, tile)
    end
  end

  def update_tree tree, environment, tile
    if tree.health <= 0
      return
    end

    # Check for Changes
    # Age
    # Fruit
    # Growth (Size, Wood qty, etc)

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
    end

    if intervals.include?(:day)
      # Update Daily
      # puts "Day @ #{args.state.calendar}"
      update_plants(args)
      update_trees(args)
      # update_animals(args)
      # update_buildings(args)
    end
  end

  def update_render_target args
    args.state.world_map.each_with_index do |row, y|
      row.each_with_index do |tile, x|
        args.outputs[:scene].primitives << {x:x*40, y:680 - y*40, w:40, h:40, path:'sprites/square/green.png'}.sprite!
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
