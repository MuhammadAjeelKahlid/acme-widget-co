# =========================================
# Acme Widget Co - Basket Coding Challenge
# =========================================
# This script models a simple sales system.
# It includes:
# - Product catalog
# - Basket with offers and delivery rules
# - Strategy-based offers (e.g., Buy One Get One Half Price)
# - Delivery charge rules based on subtotal thresholds
# Each section is commented for clarity.

# -------------------------------
# Product class
# Represents a product in the catalog.
# -------------------------------
class Product
  attr_reader :code, :name, :price

  def initialize(code:, name:, price:)
    @code = code
    @name = name
    @price = price
  end
end

# -------------------------------
# Basket class
# Holds items, applies offers, and calculates total.
# -------------------------------
class Basket
  def initialize(products:, delivery_rules:, offers:)
    @products = products
    @delivery_rules = delivery_rules
    @offers = offers
    @items = []
  end

  # Adds an item to the basket using its product code.
  def add(code)
    @items << @products.find { |p| p.code == code }
  end

  # Calculates the final total including offers and delivery charges.
  def total
    subtotal = apply_offers(@items).sum(&:price)
    total = subtotal + delivery_charge(subtotal)
    total.round(2) # Ensures two decimal precision
  end

  # Clears all items (so each run starts fresh)
  def clear
    @items.clear
  end

  private

  # Applies all active offers to the items.
  def apply_offers(items)
    @offers.reduce(items) { |current, offer| offer.apply(current) }
  end

  # Determines which delivery rule applies based on subtotal.
  def delivery_charge(subtotal)
    @delivery_rules.find { |rule| rule.applies?(subtotal) }.charge
  end
end

# -------------------------------
# BuyOneGetOneHalf
# Offer strategy: Buy one, get the second half price.
# -------------------------------
class BuyOneGetOneHalf
  def initialize(product_code)
    @product_code = product_code
  end

  # Applies the discount to matching product pairs.
  def apply(items)
    target = items.select { |i| i.code == @product_code }
    others = items.reject { |i| i.code == @product_code }

    pairs = target.each_slice(2).to_a
    discounted = pairs.flat_map do |pair|
      if pair.size == 2
        [pair[0], Product.new(code: pair[1].code, name: pair[1].name, price: pair[1].price / 2)]
      else
        pair
      end
    end

    discounted + others
  end
end

# -------------------------------
# DeliveryRule
# Defines delivery charge tiers based on subtotal.
# -------------------------------
class DeliveryRule
  attr_reader :limit, :charge

  def initialize(limit:, charge:)
    @limit = limit
    @charge = charge
  end

  # Checks whether this rule applies to a given subtotal.
  def applies?(subtotal)
    subtotal < limit
  end
end

# -------------------------------
# Setup: Product Catalog, Delivery Rules, and Offers
# -------------------------------
delivery_rules = [
  DeliveryRule.new(limit: 50, charge: 4.95),
  DeliveryRule.new(limit: 90, charge: 2.95),
  DeliveryRule.new(limit: Float::INFINITY, charge: 0)
]

offers = [BuyOneGetOneHalf.new("R01")]

products = [
  Product.new(code: "R01", name: "Red Widget", price: 32.95),
  Product.new(code: "G01", name: "Green Widget", price: 24.95),
  Product.new(code: "B01", name: "Blue Widget", price: 7.95)
]

# -------------------------------
# Run Examples
# Each scenario clears the basket after use.
# -------------------------------
basket = Basket.new(products: products, delivery_rules: delivery_rules, offers: offers)

# Example 1: B01, G01 → $37.85
basket.add("B01")
basket.add("G01")
puts "$#{'%.2f' % basket.total}"
basket.clear

# Example 2: R01, R01 → $54.37
basket.add("R01")
basket.add("R01")
puts "$#{'%.2f' % basket.total}"
basket.clear

# Example 3: R01, G01 → $60.85
basket.add("R01")
basket.add("G01")
puts "$#{'%.2f' % basket.total}"
basket.clear

# Example 4: B01, B01, R01, R01, R01 → $98.27
basket.add("B01")
basket.add("B01")
basket.add("R01")
basket.add("R01")
basket.add("R01")
puts "$#{'%.2f' % basket.total}"
basket.clear
