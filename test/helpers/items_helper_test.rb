require "test_helper"

class ItemsHelperTest < ActionView::TestCase
  test "format_price shows euros with two decimals" do
    assert_equal "€49.99", format_price(49.99)
    assert_equal "€1,000.00", format_price(1000)
  end

  test "shop_url returns http and https links" do
    assert_equal "https://www.lego.com/set", shop_url(Item.new(url: "https://www.lego.com/set"))
    assert_equal "http://shop.example", shop_url(Item.new(url: "http://shop.example"))
  end

  test "shop_url is nil for unsafe or broken links" do
    [ nil, "", "javascript:alert(1)", "ftp://files.example", "not a url", "https://" ].each do |url|
      assert_nil shop_url(Item.new(url: url)), "expected nil for #{url.inspect}"
    end
  end

  test "item_host drops the www prefix" do
    assert_equal "lego.com", item_host(Item.new(url: "https://www.lego.com/set"))
    assert_equal "shop.example", item_host(Item.new(url: "http://shop.example"))
  end

  test "item_host is nil without a valid link" do
    assert_nil item_host(Item.new(url: "javascript:alert(1)"))
  end
end
