module Main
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
      statge: 0,
      growth: 0.0,
      health: 100.0
    }
  end

  def update_plants args
    args.state.plants.each do |id, plant|
      tile = args.state.world_map[plant.y][plant.x]
      update_plant(plant, args.state.environment, tile)
    end
  end

  def update_plant plant, environment, tile
    prototype = PLANTS[plant.type]

    if plant.health <= 0
      return
    end

    if not environment.temperature.between?(prototype.min_temperature, prototype.max_temperature)
      return
    end

    if tile.water <= 0
      return
    end

    if tile.fertility <= 0
      return
    end

    growth = prototype.growth_rate

    growth *= environment.sunlight
    growth *= tile.fertility / 100.0


    stage = (growth / 100.0 * prototype.growth_stages).floor

    plant.stage = [stage, prototype.growth_stages - 1].min

    plant.growth += growth
    tile.water -= prototype.water_consumption
  end

  def plant_sprite plant
    prototype = PLANTS[plant.type]
    stage = plant_stage(plant)

    prototype.stage_sprites[stage]
  end
end
