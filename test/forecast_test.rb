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
  midnight = ((now + offset * 3600) / 86_400).floor * 86_400 - offset * 3600
  {
    'tzoffset' => offset,
    'currentConditions' => {
      'datetimeEpoch' => now - 600, 'temp' => 18, 'humidity' => 70,
      'windspeed' => 12, 'icon' => 'cloudy'
    },
    'days' => 2.times.map do |day|
      { 'hours' => 24.times.map do |hour|
        { 'datetimeEpoch' => (midnight + (day * 24 + hour) * 3600).to_i,
          'precipprob' => 0, 'precip' => 0, 'preciptype' => nil, 'icon' => 'cloudy' }
      end }
    end,
    'trmnl' => {
      'system' => { 'timestamp_utc' => Time.at(now).utc.iso8601 },
      'plugin_settings' => { 'custom_fields_values' => {} }
    }
  }
end

def upcoming(data)
  now = Time.iso8601(data.dig('trmnl', 'system', 'timestamp_utc')).to_i
  data.fetch('days').flat_map { |day| day.fetch('hours') }
      .select { |hour| hour.fetch('datetimeEpoch') > now }
end

def wet(hour, chance: 60, amount: 1, type: ['rain'])
  hour.merge!('precipprob' => chance, 'precip' => amount, 'preciptype' => type)
end

cases = []
add = lambda do |name, state, expected = {}, data = forecast, &change|
  change&.call(data)
  cases << [name, state, expected, data]
end

add.call('dry', 'dry')
add.call('single-rain', 'rain', { time: '10:00–11:00' }) { |d| wet(upcoming(d)[0]) }
add.call('threshold-single', 'rain') { |d| wet(upcoming(d)[0], chance: 50) }
add.call('below-probability', 'dry') { |d| wet(upcoming(d)[0], chance: 49) }
add.call('below-amount', 'dry') { |d| wet(upcoming(d)[0], amount: 0.9) }
add.call('consecutive-rain', 'rain', { time: '10:00–11:00' }) do |d|
  upcoming(d).first(2).each { |h| wet(h, chance: 40, amount: 0.5) }
end
add.call('separated-light-rain', 'dry') do |d|
  [0, 2].each { |i| wet(upcoming(d)[i], chance: 40, amount: 0.5) }
end
add.call('mixed-only', 'uncertain') { |d| wet(upcoming(d)[0], type: %w[rain snow]) }
add.call('mixed-with-confirmed-rain', 'rain', { time: '12:00–13:00' }) do |d|
  wet(upcoming(d)[0], type: %w[rain snow])
  wet(upcoming(d)[2])
end
add.call('mixed-does-not-bridge-rain', 'uncertain') do |d|
  [0, 2].each { |i| wet(upcoming(d)[i], chance: 40, amount: 0.5) }
  wet(upcoming(d)[1], type: %w[rain snow])
end
add.call('untyped-wet', 'uncertain') { |d| wet(upcoming(d)[0], type: nil) }
add.call('unsupported-wet', 'uncertain') { |d| wet(upcoming(d)[0], type: ['ice']) }
add.call('snow-only', 'dry', { art: ['snowy-square'] }) do |d|
  d['currentConditions']['temp'] = 2
  wet(upcoming(d)[0], type: ['snow'])
end
add.call('missing-amount', 'unknown') { |d| upcoming(d)[0].delete('precip') }
add.call('missing-probability', 'unknown') { |d| upcoming(d)[0].delete('precipprob') }
add.call('string-probability', 'unknown') { |d| upcoming(d)[0]['precipprob'] = '60' }
add.call('negative-rain', 'unknown') { |d| upcoming(d)[0]['precip'] = -1 }
add.call('invalid-probability', 'unknown') { |d| upcoming(d)[0]['precipprob'] = 101 }
add.call('missing-hour', 'unknown') { |d| upcoming(d)[2]['datetimeEpoch'] += 3600 }
add.call('short-window', 'unknown') { |d| d['days'] = [{ 'hours' => upcoming(d).first(9) }] }
add.call('expired-observation', 'unknown') { |d| d['currentConditions']['datetimeEpoch'] -= 4800 }
add.call('freshness-boundary', 'dry') { |d| d['currentConditions']['datetimeEpoch'] -= 4799 }
add.call('future-observation', 'unknown') { |d| d['currentConditions']['datetimeEpoch'] += 601 }
add.call('missing-offset', 'unknown') { |d| d.delete('tzoffset') }
add.call('empty-payload', 'unknown', {}, { 'trmnl' => forecast['trmnl'] })
add.call('missing-temperature', 'rain') do |d|
  d['currentConditions'].delete('temp')
  wet(upcoming(d)[0])
end
add.call('cold-rain', 'rain', { art: %w[cold-rain cold-rain-bus] }) do |d|
  d['currentConditions']['temp'] = 2
  wet(upcoming(d)[0])
end
add.call('mild-rain', 'rain', { art: ['mild-drizzle-market'] }) { |d| wet(upcoming(d)[0]) }
add.call('mild-downpour', 'rain', { art: ['mild-downpour-kiosk'] }) do |d|
  wet(upcoming(d)[0], amount: 2.5)
end
add.call('warm-sunshower', 'rain', { art: ['sunny-rain'] }) do |d|
  d['currentConditions'].merge!('temp' => 28, 'icon' => 'clear-day')
  wet(upcoming(d)[0])
end
add.call('midnight', 'rain', { time: '23:00–00:00' },
         forecast(now: Time.utc(2026, 12, 13, 22, 30).to_i)) { |d| wet(upcoming(d)[0]) }
add.call('fractional-offset', 'rain', { time: '15:00–16:00' }, forecast(offset: 5.75)) do |d|
  wet(upcoming(d)[0])
end
add.call('spring-dst', 'rain', { time: '01:00–03:00' },
         forecast(now: Time.utc(2026, 3, 29, 0, 30).to_i)) do |d|
  transition = Time.utc(2026, 3, 29, 1).to_i
  d['days'].each do |day|
    day['hours'].each { |h| h['tzoffset'] = h['datetimeEpoch'] < transition ? 1 : 2 }
  end
  wet(upcoming(d)[0])
end

# Exercise all three daily phrases for every mood, including the longest copy.
%w[clear rain storm wind heavy sunshowers drizzle clearing heat autumn cold].each do |mood|
  3.times do |day|
    month = mood == 'autumn' ? 11 : 12
    date = mood == 'autumn' ? 8 : 13
    data = forecast(now: Time.utc(2026, month, date + day, 9, 30).to_i)
    case mood
    when 'rain', 'storm', 'wind', 'heavy', 'sunshowers'
      wet(upcoming(data)[0], amount: mood == 'heavy' ? 2.5 : 1)
      upcoming(data)[0]['icon'] = 'thunder-rain' if mood == 'storm'
      data['currentConditions']['windspeed'] = 40 if mood == 'wind'
      data['currentConditions']['icon'] = 'clear-day' if mood == 'sunshowers'
    when 'drizzle'
      wet(upcoming(data)[0], chance: 40, amount: 0.1)
    when 'clearing'
      data['currentConditions']['icon'] = 'rain'
    when 'heat'
      data['currentConditions'].merge!('temp' => 28, 'icon' => 'clear-day')
    when 'cold'
      data['currentConditions']['temp'] = 2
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
raise 'Application identifier missing' unless settings['polling_headers'].include?('User-Agent: TRMNL-Umbrella-Today/')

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
               'uncertain' => language == 'English' ? 'Uncertain forecast' : 'Previsión incierta',
               'unknown' => language == 'English' ? 'No data' : 'Sin datos' }.fetch(state)
    check.call(html.match?(/<p class="value [^"]*">#{Regexp.escape(answer)}<\/p>/), 'wrong answer or language')
    check.call(html.include?('href="https://www.visualcrossing.com/"'), 'missing attribution')
    check.call(html.include?(expected[:time]), 'wrong local interval') if expected[:time]
    art = html[/<img[^>]+src="([^"]+)"/, 1]
    if %w[unknown uncertain].include?(state)
      check.call(art.nil?, 'unknown weather must not imply a scene')
      check.call(!html.include?('aria-label="Lluvia"') && !html.include?('aria-label="Rain"'), 'invented rain probability')
      check.call(html.include?('<dl') == (state == 'uncertain'), 'incorrect handling of available readings')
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
