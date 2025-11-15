require "test_helper"

class TemperatureControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get temperature_index_url
    assert_response :success
  end

  test "should get show_temperature" do
    get temperature_show_temperature_url
    assert_response :success
  end

  # Additional tests to add
  # - ensure http doens't make network calls upon cache hit
  # - ensure param validation returning errors for invalid input
  # - green path tests - valid address - returns temperature
  # - test error states
  # - invalid state or city or address
end
