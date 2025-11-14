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
end
