module Main

  def update_environment args
    calendar = args.state.calendar
    weather = args.state.weather
    environment = args.state.environment

    environment.sunlight = calculate_sunlight(calendar)
    environment.sunlight *= weather.sunlight_modifier
    # Daily Mx should eventually have seasonal variations
    environment.sunlight_max = 1.0 * weather.sunlight_modifier
    environment.temperature = calculate_temperature(calendar, environment)
    environment.temperature_high = daily_max_temperature(calendar)
  end

  def calculate_sunlight calendar
    hour = calendar[:hour] + calendar[:minute] / 60.0

    sunrise = 6.0
    sunset = 18.0

    return 0.0 if hour < sunrise
    return 0.0 if hour >= sunset

    progress = (hour - sunrise) / (sunset - sunrise)

    Math.sin(progress * Math::PI)
  end

  def calculate_temperature calendar, environment
    seasonal_temperature = {
      spring: 18.0,
      summer: 30.0,
      autumn: 20.0,
      winter: 8.0
    }

    base = seasonal_temperature[calendar[:season]]

    hour = calendar[:hour] + calendar[:minute] / 60.0

    daily_variation = Math.sin(((hour - 9.0) / 24.0) * Math::PI * 2) * 6.0

    base + daily_variation
  end

  def daily_max_temperature calendar
    seasonal_temperature = {
      spring: 18.0,
      summer: 30.0,
      autumn: 20.0,
      winter: 8.0
    }

    seasonal_temperature[calendar[:season]] + 6.0
  end

  def render_env args
    calendar = args.state.calendar
    environment = args.state.environment
    args.outputs <<{x:1080, y:590, text:"#{calendar.season}"}.label!
    args.outputs <<{x:1080, y:570, text:"Temp: %02d" % [environment.temperature]}.label!
    args.outputs <<{x:1080, y:550, text:"Brightness: %02d%" % [environment.sunlight*100]}.label!
  end
end
