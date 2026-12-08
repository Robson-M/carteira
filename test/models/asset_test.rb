require "test_helper"

class AssetTest < ActiveSupport::TestCase
  test "requires name" do
    asset = assets(:itsa4)
    asset.name = ""
    assert_not asset.valid?
  end

  test "rejects negative quantity" do
    asset = assets(:itsa4)
    asset.quantity = -1
    assert_not asset.valid?
  end

  test "new asset goes to the end of the category" do
    asset = categories(:acoes).assets.create!(name: "BBAS3")
    assert_equal 3, asset.position
  end

  test "keeps explicit position" do
    asset = categories(:acoes).assets.create!(name: "BBAS3", position: 1)
    assert_equal 1, asset.position
  end

  test "result is balance minus invested" do
    assert_equal 500, assets(:itsa4).result
  end
end
