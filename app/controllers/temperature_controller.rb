require 'net/http'
require 'json'

class TemperatureController < ApplicationController
  def index
    temperature = flash[:temperature] 

    unless temperature.nil?
      @temp_at_time = temperature.dig("time")
      @temp = temperature.dig("temperature")
      @temp_unit = temperature.dig("temperature_unit")
    end
  end

  def show_temperature
    @zip_code = params[:zip_code]
    if validate_zip_code
      redirect_to temperature_index_path, alert: validate_zip_code
      return
    end

    temperature = fetch_temperature
    if temperature.nil?
      redirect_to temperature_index_path, alert: "Could not fetch temperature data"
      return
    end
  end

  private

  def validate_zip_code
    unless @zip_code.present?
      return "Please enter a zip code"
    end

    unless @zip_code.length == 5
      return "Zip code must be 5 digits"
    end
    
    unless @zip_code.match?(/\A\d+\z/)
      return "Zip code must be numbers only"
    end
    
    nil
  end

  def fetch_temperature
    geocode_response = fetch_geocode_data
    if geocode_response.nil? || geocode_response.empty?
      redirect_to temperature_index_path, alert: "Could not find location for zip code #{@zip_code}"
      return
    end
    
    lat = geocode_response[:lat]
    long = geocode_response[:long]
    zip_code = geocode_response[:zip_code]

    temperature = Rails.cache.fetch("Temperature::#{zip_code}", expires_in: 1.seconds) do
      fetch_temperature_by_lat_long(lat, long)
    end

    flash[:temperature] = temperature
    redirect_to temperature_index_path
  end

  def http_client(uri)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.verify_mode = OpenSSL::SSL::VERIFY_NONE
    
    request = Net::HTTP::Get.new(uri)
    response = http.start { |h| h.request(request) }
    
    unless response.is_a?(Net::HTTPSuccess)
      raise "Client Error: #{response.code} #{response.message}"
    end

    response
  end

  def fetch_geocode_data(street = "4600 Silver Hill Rd", city = "Washington", state = "DC")
    uri = URI("https://geocoding.geo.census.gov/geocoder/locations/address?street=#{street}&city=#{city}&state=#{state}&benchmark=4&format=json")
    client_response = http_client(uri)
    data = JSON.parse(client_response.body)

    {
      lat: data.dig("result", "addressMatches", 0, "coordinates", "y"),
      long: data.dig("result", "addressMatches", 0, "coordinates", "x"),
      zip_code: data.dig("result", "addressMatches", 0, "addressComponents", "zip")
    }
  rescue => e
    Rails.logger.error "Geocoding error: #{e.message}"
    nil
  end

  def fetch_temperature_by_lat_long(lat, long)
    uri = URI("https://api.open-meteo.com/v1/forecast?latitude=#{lat}&longitude=#{long}&current_weather=true")
    
    client_response = http_client(uri)
    data = JSON.parse(client_response.body)

    {
      time: data.dig("current_weather", "time"),
      temperature: data.dig("current_weather", "temperature"),
      temperature_unit: data.dig("current_weather_units", "temperature")
    }
  rescue => e
    Rails.logger.error "Weather points error: #{e.message}"
    nil
  end
end
