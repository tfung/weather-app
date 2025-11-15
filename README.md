# Temperature By Address App

This application when provided an address, city and state will provide the current temperature of the location.

## Demo

TBD

## Sequence Diagram

```mermaid

sequenceDiagram
    actor user

    user ->>+ TemperatureService: 
    TemperatureService ->>+ GeoCodingService: street, city, state
    GeoCodingService -->>- TemperatureService: lat, long, zip_code

    TemperatureService ->>+ WeatherForcastingService: lat, long
    WeatherForcastingService -->>- TemperatureService: temperature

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