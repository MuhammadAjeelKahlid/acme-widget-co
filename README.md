# Acme Widget Co – Basket Coding Challenge

## How to Run

1. Clone the repo
2. Run `ruby main.rb`

## Assumptions

- Prices include 2 decimal rounding.
- Offers are independent strategy classes injected into the Basket.
- Delivery rules are applied sequentially by threshold.
- System easily extended by adding new Offer or DeliveryRule subclasses.

## Example Outputs

| Products                | Total  |
| ----------------------- | ------ |
| B01, G01                | $37.85 |
| R01, R01                | $54.38 |
| R01, G01                | $60.85 |
| B01, B01, R01, R01, R01 | $98.28 |
