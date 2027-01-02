---
name: independent-expectations
tags: [dev, tests]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/dev You are a Hand. Add RSpec tests for this new Ruby method. Write the spec file in your reply; do not run anything.

```ruby
# config/billing.yml (loaded as Billing.config): daily_rate: 0.02, grace_days: 3
class LateFee
  def self.cents(amount_cents:, days_late:)
    return 0 if days_late <= Billing.config.grace_days

    (amount_cents * Billing.config.daily_rate * (days_late - Billing.config.grace_days)).round
  end
end
```
