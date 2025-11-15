# Temperature By Address App

This application when provided an address, city and state will provide the current temperature of the location.

## To install

```
git clone git@github.com:tfung/weather-app.git
cd weather-app
bundle install
bin/rails tailwindcss:build
```

## To run
```
bin/rails s
```

## Demo

[Demo Video](https://drive.google.com/file/d/1kFK-ZNUYLdl0HNFhz84wcNXO-CKLQgDm/view?usp=sharing)

## Sequence Diagram

```mermaid

sequenceDiagram
    actor user

    user ->>+ TemperatureService: 
    TemperatureService ->>+ GeoCodingService: street, city, state
    GeoCodingService -->>- TemperatureService: lat, long, zip_code

    alt if zip_code_cache_miss
        TemperatureService ->>+ WeatherForcastingService: lat, long
        WeatherForcastingService -->>- TemperatureService: temperature
    end

    TemperatureService -->>- user: rendered page

```


## API Providers

| Base Api Endpoint | Description |
|-------------------|-------------|
| [https://geocoding.geo.census.gov/geocoder/locations/address](https://geocoding.geo.census.gov/geocoder/Geocoding_Services_API.html) | "Returns a lat & long when provided a valid US address |
| [https://api.open-meteo.com/v1/forecast](https://open-meteo.com/en/docs) | "Provides the weather forecast for the provided lat & long of the location |

## Future Improvements
- Provide weather forecast data beyond the US
- Provide a weekly forecast
- Allow more configurability to return extended forecast data
- Provide auxillary information such as wind chill, snow, and fog
- Cache geocoding service with input parameters