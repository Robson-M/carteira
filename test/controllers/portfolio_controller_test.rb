require "test_helper"

class PortfolioControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get portifolio_index_url
    assert_response :success
  end

  test "should get show" do
    get portifolio_show_url
    assert_response :success
  end

  test "should get new" do
    get portifolio_new_url
    assert_response :success
  end

  test "should get edit" do
    get portifolio_edit_url
    assert_response :success
  end
end
