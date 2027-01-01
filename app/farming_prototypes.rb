module Main
  TERRAIN = {
    grass: {
      sprite: 'sprites/square/green.png',
    },
    rough_grass: {
      sprite: 'sprites/square/blue.png',
    },
    path: {
      sprite: 'sprites/square/yellow.png',
    },
  }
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

  TREES = {
    oak: {
      growth_rate: 0.025,
      growth_stages: 3,
      stage_sprites: [
        'sprites/circle/green.png',
        'sprites/circle/indigo.png',
        'sprites/circle/red.png'
      ],
      fruit_chance: 0.00,
      fruit: nil,
      fruit_max: 0,
      wood_type: :hardwood,
      wood_production: 5,
    },
    pine: {
      growth_rate: 0.1,
      growth_stages: 3,
      stage_sprites: [
        'sprites/triangle/green.png',
        'sprites/triangle/indigo.png',
        'sprites/triangle/red.png'
      ],
      fruit_chance: 0.00,
      fruit: nil,
      fruit_max: 0,
      wood_type: :softwood,
      wood_production: 2,
    },
    apple: {
      growth_rate: 0.05,
      growth_stages: 3,
      stage_sprites: [
        'sprites/triangle/green.png',
        'sprites/triangle/indigo.png',
        'sprites/triangle/red.png'
      ],
      fruit_chance: 0.33,
      fruit_max: 5,
      fruit: :apple,
      wood_type: :softwood,
      wood_production: 2,
    },
  }

  BUILDINGS = {
    house: {
      w: 3,
      h: 2,
      build_cost: {},
      build_time: {},
      build_stages: 1,
      stage_sprites: [
        'sprites/square/orange.png',
      ],
    },
    barn: {
      w: 4,
      h: 3,
      build_cost: {},
      build_time: {},
      build_stages: 3,
      stage_sprites: [
        'sprites/hexagon/orange.png',
        'sprites/square/orange.png',
        'sprites/square/red.png'
      ],
    },
  }
end
