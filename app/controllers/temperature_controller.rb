class TemperatureController < ApplicationController
  def index
  end

  def save

    @zip_code = params[:zip_code]
    
    zip_code_error = validate_zip_code
    if zip_code_error.present?
      redirect_to temperature_index_path, alert: zip_code_error
    end

    # https://nominatim.openstreetmap.org/search?postalcode=30043&countrycodes=us&format=json
    # gets lat long
    # https://api.weather.gov/points/33.9968,-84.016

    nil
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
end
