require "test_helper"

class TemperatureControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get temperature_index_url
    assert_response :success
  end

  test "should get save" do
    get temperature_save_url
    assert_response :success
  end
end
