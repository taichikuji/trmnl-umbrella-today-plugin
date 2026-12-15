# frozen_string_literal: true

# Match TRMNL's server clock; the template applies the forecast's local offset.
ENV['TZ'] = 'UTC'

require 'json'
require 'time'
require 'yaml'
require 'trmnl/liquid'

ROOT = File.expand_path('..', __dir__)
SOURCE = File.join(ROOT, 'TRMNL/src')
FORMATS = %w[full half_horizontal half_vertical quadrant].freeze

def forecast(now: Time.utc(2026, 12, 13, 9, 30).to_i, offset: 1)
  offset_seconds = (offset * 3600).to_i
  start = now - (now + offset_seconds) % 3600
  {
    'utc_offset_seconds' => offset_seconds,
    'current' => {
      'time' => now - 600, 'temperature_2m' => 18, 'relative_humidity_2m' => 70,
      'wind_speed_10m' => 12, 'weather_code' => 3
    },
    'hourly' => {
      'time' => Array.new(12) { |i| start + i * 3600 },
      'precipitation_probability' => [0] * 12, 'rain' => [0] * 12,
      'showers' => [0] * 12, 'snowfall' => [0] * 12
    },
    'trmnl' => {
      'system' => { 'timestamp_utc' => Time.at(now).utc.iso8601 },
      'plugin_settings' => { 'custom_fields_values' => {} }
    }
  }
end

def wet(data, index = 1, chance: 60, amount: 1, showers: 0, snow: 0)
  hourly = data.fetch('hourly')
  hourly['precipitation_probability'][index] = chance
  hourly['rain'][index] = amount
  hourly['showers'][index] = showers
  hourly['snowfall'][index] = snow
end

cases = []
add = lambda do |name, state, expected = {}, data = forecast, &change|
  change&.call(data)
  cases << [name, state, expected, data]
end

add.call('dry', 'dry')
add.call('single-rain', 'rain', { time: '10:00–11:00' }) { |d| wet(d) }
add.call('threshold-single', 'rain') { |d| wet(d, chance: 50) }
add.call('below-probability', 'dry') { |d| wet(d, chance: 49) }
add.call('below-amount', 'dry') { |d| wet(d, amount: 0.9) }
add.call('consecutive-rain', 'rain', { time: '10:00–11:00' }) do |d|
  [1, 2].each { |i| wet(d, i, chance: 40, amount: 0.5) }
end
add.call('separated-light-rain', 'dry') do |d|
  [1, 3].each { |i| wet(d, i, chance: 40, amount: 0.5) }
end
add.call('showers-only', 'rain') { |d| wet(d, amount: 0, showers: 1) }
add.call('mixed', 'rain') { |d| wet(d, amount: 0.4, showers: 0.6, snow: 1) }
add.call('light-sleet', 'dry') { |d| wet(d, amount: 0.2, snow: 2) }
add.call('sleet-then-rain', 'rain', { time: '12:00–13:00' }) do |d|
  wet(d, amount: 0.2, snow: 1)
  wet(d, 3)
end
add.call('sleet-pair', 'rain') do |d|
  wet(d, amount: 0.3, snow: 1)
  wet(d, 2, amount: 0.7)
end
add.call('snow-only', 'dry', { art: ['snowy-square'] }) do |d|
  d['current']['temperature_2m'] = 2
  wet(d, amount: 0, snow: 2)
end
add.call('last-hour', 'rain') { |d| wet(d, 10) }
add.call('outside-window', 'dry') { |d| wet(d, 0); wet(d, 11) }
%w[rain showers snowfall precipitation_probability].each do |field|
  add.call("missing-#{field}", 'unknown') { |d| d['hourly'][field][1] = nil }
  add.call("negative-#{field}", 'unknown') { |d| d['hourly'][field][1] = -1 }
end
add.call('string-probability', 'unknown') { |d| d['hourly']['precipitation_probability'][1] = '60' }
add.call('invalid-probability', 'unknown') { |d| wet(d, chance: 101) }
add.call('missing-hour', 'unknown') { |d| d['hourly']['time'][3] += 3600 }
add.call('short-window', 'unknown') { |d| d['hourly']['time'].pop(2) }
add.call('stale-observation', 'dry') { |d| d['current']['time'] -= 4800 }
add.call('freshness-boundary', 'dry') { |d| d['current']['time'] -= 4799 }
add.call('future-observation', 'unknown') { |d| d['current']['time'] += 601 }
add.call('missing-offset', 'unknown') { |d| d.delete('utc_offset_seconds') }
add.call('empty-payload', 'unknown', {}, { 'trmnl' => forecast['trmnl'] })
add.call('missing-temperature', 'rain') do |d|
  d['current'].delete('temperature_2m')
  wet(d)
end
add.call('cold-rain', 'rain', { art: %w[cold-rain cold-rain-bus] }) do |d|
  d['current']['temperature_2m'] = 2
  wet(d)
end
add.call('mild-rain', 'rain', { art: ['mild-drizzle-market'] }) { |d| wet(d) }
add.call('mild-downpour', 'rain', { art: ['mild-downpour-kiosk'] }) do |d|
  wet(d, amount: 2.5)
end
add.call('warm-sunshower', 'rain', { art: ['sunny-rain'] }) do |d|
  d['current'].merge!('temperature_2m' => 28, 'weather_code' => 0)
  wet(d)
end
add.call('midnight', 'rain', { time: '23:00–00:00' },
         forecast(now: Time.utc(2026, 12, 13, 22, 30).to_i)) { |d| wet(d) }
add.call('fractional-offset', 'rain', { time: '15:00–16:00' }, forecast(offset: 5.75)) do |d|
  wet(d)
end
add.call('old-window', 'unknown') { |d| d['hourly']['time'].map! { |t| t - 7200 } }

# Exercise all three daily phrases for every mood, including the longest copy.
%w[clear rain storm wind heavy sunshowers drizzle clearing heat autumn cold].each do |mood|
  3.times do |day|
    month = mood == 'autumn' ? 11 : 12
    date = mood == 'autumn' ? 8 : 13
    data = forecast(now: Time.utc(2026, month, date + day, 9, 30).to_i)
    case mood
    when 'rain', 'storm', 'wind', 'heavy', 'sunshowers'
      wet(data, amount: mood == 'heavy' ? 2.5 : 1)
      data['current']['weather_code'] = 95 if mood == 'storm'
      data['current']['wind_speed_10m'] = 40 if mood == 'wind'
      data['current']['weather_code'] = 0 if mood == 'sunshowers'
    when 'drizzle'
      wet(data, chance: 40, amount: 0.1)
    when 'clearing'
      data['current']['weather_code'] = 61
    when 'heat'
      data['current'].merge!('temperature_2m' => 28, 'weather_code' => 0)
    when 'cold'
      data['current']['temperature_2m'] = 2
    end
    state = %w[rain storm wind heavy sunshowers].include?(mood) ? 'rain' : 'dry'
    add.call("phrase-#{mood}-#{day}", state, { mood: mood }, data)
  end
end

settings = YAML.safe_load_file(File.join(SOURCE, 'settings.yml'))
raise 'Public refresh floor must be 30 minutes' unless settings['refresh_interval_floor'] == 30
raise 'Default polling must respect its floor' unless settings['refresh_interval'] >= 30
raise 'Expected a single native GET' unless settings['strategy'] == 'polling' &&
  settings['polling_verb'] == 'GET' && settings['polling_url'].lines.size == 1
raise 'Wrong provider' unless settings['polling_url'].start_with?('https://api.open-meteo.com/v1/forecast?')

renders = 0
rotations = Hash.new { |hash, key| hash[key] = [] }
render_dir = ENV['UMBRELLA_RENDER_DIR']
cases.each do |name, state, expected, data|
  %w[Spanish English].product(FORMATS).each do |language, format|
    payload = Marshal.load(Marshal.dump(data))
    payload['trmnl']['plugin_settings']['custom_fields_values']['language'] = language
    # trmnlp installations may expose either version of the official library API.
    builder = TRMNL::Liquid.respond_to?(:new) ? :new : :build_environment
    environment = TRMNL::Liquid.public_send(builder) { |env| env.error_mode = :strict }
    source = File.read(File.join(SOURCE, 'shared.liquid')) + File.read(File.join(SOURCE, "#{format}.liquid"))
    html = Liquid::Template.parse(source, environment: environment).render!(payload, strict_filters: true)
    check = lambda do |condition, message|
      raise "#{name}/#{language}/#{format}: #{message}" unless condition
    end
    check.call(html.include?(%(data-umbrella-state="#{state}")), "expected #{state}")
    check.call(!html.include?('Liquid error'), 'Liquid rendering error')
    answer = { 'dry' => 'NO', 'rain' => language == 'English' ? 'YES' : 'SÍ',
               'unknown' => language == 'English' ? 'No data' : 'Sin datos' }.fetch(state)
    check.call(html.match?(/<p class="value [^"]*">#{Regexp.escape(answer)}<\/p>/), 'wrong answer or language')
    check.call(html.include?('href="https://open-meteo.com/"'), 'missing attribution')
    check.call(html.include?(expected[:time]), 'wrong local interval') if expected[:time]
    if %w[stale-observation freshness-boundary].include?(name)
      label = language == 'English' ? 'Stale data' : 'Datos antiguos'
      check.call(html.include?(label) == (name == 'stale-observation'), 'incorrect freshness')
      check.call(html.include?('09:00 ·'), 'wrong observation time') if name == 'stale-observation'
    end
    check.call(!html.include?(' · '), 'orphan time separator') if name == 'empty-payload'
    art = html[/<img[^>]+src="([^"]+)"/, 1]
    if state == 'unknown'
      check.call(!html.include?('<img'), 'unknown weather must not imply a scene')
      check.call(!html.include?('aria-label="Lluvia"') && !html.include?('aria-label="Rain"'), 'invented rain probability')
      check.call(!html.include?('<dl'), 'incorrect handling of available readings')
    else
      check.call(!art.nil? && File.file?(File.join(ROOT, 'media', File.basename(art))), 'missing artwork')
      check.call(!html[/<p class="description [^"]*">(.*?)<\/p>/m, 1].to_s.strip.empty?, 'missing phrase')
    end
    if expected[:art]
      check.call(expected[:art].include?(File.basename(art.to_s, '.webp')), 'wrong clothing or rain intensity')
    end
    if expected[:mood] && format == 'full'
      rotations[[expected[:mood], language]] << html[/<p class="description [^"]*">(.*?)<\/p>/m, 1]
    end
    if render_dir
      File.write(File.join(render_dir, "#{name}-#{language}-#{format}.html"), html)
    end
    renders += 1
  end
end

rotations.each do |(mood, language), phrases|
  raise "#{mood}/#{language}: daily phrase rotation failed" unless phrases.uniq.size == 3
end

puts "Passed #{cases.size} forecast scenarios across both languages and all four layouts (#{renders} renders)."
puts 'Polling settings, attribution and referenced artwork passed.'
