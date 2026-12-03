module ItemsHelper
  # "€49.99" — one place to change the currency
  def format_price(price)
    number_to_currency(price, unit: "€")
  end

  # The item's url if it's a real http(s) link, otherwise nil. Views link to this,
  # never to item.url directly, so a `javascript:` url can't become a clickable link.
  def shop_url(item)
    return if item.url.blank?

    uri = URI.parse(item.url)
    uri.to_s if uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    nil
  end

  # "lego.com" for https://www.lego.com/..., nil when there's no valid shop url
  def item_host(item)
    url = shop_url(item)
    URI.parse(url).host.delete_prefix("www.") if url
  end
end
