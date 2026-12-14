# Discount acceptance

As an order clerk I want to apply a whole percentage without exceeding my authorization.

- AC-01. When I select 0%, the service shall return the original subtotal.
- AC-02. When I select 10% on 100, the service shall return 90.
- AC-03. When I select 11%, the service shall reject the order before calling persistence.

This example excludes tax, conversion and line-level rounding.
