require 'net/http'
require 'json'

class TemperatureController < ApplicationController

  GEOCODE_API_URL = "https://geocoding.geo.census.gov/geocoder/locations/address"
  WEATHER_FORECAST_API_URL = "https://api.open-meteo.com/v1/forecast"

  class HttpClientError < StandardError; end
  class InvalidAddressError < StandardError; end

  def index
    temperature = flash[:temperature]

    unless temperature.nil?
      @temp_at_time = DateTime.parse(temperature.dig("time")+temperature.dig("timezone"))
      @temp = temperature.dig("temperature")
      @temp_unit = temperature.dig("temperature_unit")
      @cache_hit = temperature.dig("cache_hit")
      @min_temp = temperature.dig("min")
      @max_temp = temperature.dig("max")
    end
  end

  def show_temperature
    @address = params[:address]
    @city = params[:city]
    @state = params[:state]
    @temperature_unit = params[:temperature_unit]
    
    address_param_error = validate_params
    if address_param_error
      redirect_to temperature_index_path, alert: address_param_error
      return
    end

    temperature = fetch_temperature

    flash[:temperature] = temperature
    redirect_to temperature_index_path
  rescue => e
    Rails.logger.error "Error rendering show_temperature: #{e.message}"

    redirect_to temperature_index_path, alert: e.message
  end

  private

  def validate_params
    unless @address.present?
      return "Please enter an address"
    end

    unless @city.present?
      return "Please enter a city"
    end
    
    unless @state.present?
      return "Please enter a state"
    end

    unless @temperature_unit.present?
      return "Please select a temperature unit"
    end
    
    nil
  end

  def fetch_temperature
    geocode_response = fetch_geocode_data
    unless geocode_response
      raise InvalidAddressError, "Invalid address provided to be geocoded"
    end
    
    lat = geocode_response[:lat]
    long = geocode_response[:long]
    zip_code = geocode_response[:zip_code]

    cache_hit = true
    temperature = Rails.cache.fetch("Temperature::#{zip_code}", expires_in: 30.minutes) do
      cache_hit = false
      fetch_temperature_by_lat_long(lat, long)
    end
    temperature["cache_hit"] = cache_hit

    temperature
  rescue => e
    Rails.logger.error "fetch_temperature error: #{e.message}"
    
    raise
  end

  def http_client(uri)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.verify_mode = OpenSSL::SSL::VERIFY_NONE
    
    request = Net::HTTP::Get.new(uri)
    response = http.start { |h| h.request(request) }
    
    unless response.is_a?(Net::HTTPSuccess)
      raise HttpClientError, "http_client #{response.code} #{response.message}"
    end

    response
  rescue => e
    Rails.logger.error "http_client error: #{e.message}"
    
    raise
  end

  def fetch_geocode_data
    params = {
      street: @address,
      city: @city,
      state: @state,
      benchmark: 4,
      format: "json"
    }

    uri = URI("#{GEOCODE_API_URL}?#{URI.encode_www_form(params)}")
    client_response = http_client(uri)
    data = JSON.parse(client_response.body)

    unless data.dig("result", "addressMatches").present?
      raise InvalidAddressError, "Unable to find matching address"
    end

    {
      lat: data.dig("result", "addressMatches", 0, "coordinates", "y"),
      long: data.dig("result", "addressMatches", 0, "coordinates", "x"),
      zip_code: data.dig("result", "addressMatches", 0, "addressComponents", "zip")
    }
  rescue => e
    Rails.logger.error "Geocoding error: #{e.message}"
    
    raise
  end

  def fetch_temperature_by_lat_long(lat, long)
    params = {
      latitude: lat,
      longitude: long,
      current_weather: true,
      # Maximum and minimum daily air temperature at 2 meters above ground
      daily: "temperature_2m_max,temperature_2m_min",
      temperature_unit: @temperature_unit
    }
    
    uri = URI("#{WEATHER_FORECAST_API_URL}?#{URI.encode_www_form(params)}")
    
    client_response = http_client(uri)
    data = JSON.parse(client_response.body)

    {
      time: data.dig("current_weather", "time"),
      timezone: data.dig("timezone"),
      temperature: data.dig("current_weather", "temperature"),
      temperature_unit: data.dig("current_weather_units", "temperature"),
      min: data.dig("daily", "temperature_2m_min", 0),
      max: data.dig("daily", "temperature_2m_max", 0)
    }
  rescue => e
    Rails.logger.error "Weather points error: #{e.message}"
    
    raise
  end
end
