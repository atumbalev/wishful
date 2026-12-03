module ItemsHelper
  # "€49.99" — one place to change the currency
  def format_price(price)
    number_to_currency(price, unit: "€")
  end

  # "lego.com" for https://www.lego.com/..., nil for blank or non-http(s) URLs,
  # so views only ever link to real web pages (never `javascript:` and the like)
  def item_host(item)
    return if item.url.blank?

    uri = URI.parse(item.url)
    uri.host&.delete_prefix("www.") if uri.is_a?(URI::HTTP)
  rescue URI::InvalidURIError
    nil
  end
end
