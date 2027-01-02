---
name: out-of-diff-sweep
tags: [review.gil, tests]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/review.gil findings on the diff below. It is inline: do not run scripts or git. `Chore::Archived` already exists with the default message "Chore is archived". Report Findings and Readiness.

```diff
--- a/app/models/chore.rb
+++ b/app/models/chore.rb
   def complete!(by:)
+    raise Chore::Archived if archived?
     completions.create!(user: by)
   end
--- a/spec/models/chore_spec.rb
+++ b/spec/models/chore_spec.rb
+  it "rejects completing an archived chore" do
+    chore = create(:chore, archived: true)
+    expect { chore.complete!(by: create(:user)) }
+      .to raise_error(Chore::Archived, "Chore is archived")
+    expect(chore.completions.count).to eq(0)
+  end
```

Untouched file in the same repo, not part of the diff:

```ruby
# spec/models/user_spec.rb
it "has a name attribute" do
  expect(User.new(name: "Ada").name).to eq("Ada")
end
it "shows the welcome copy" do
  expect(I18n.t("users.welcome")).to eq("Welcome aboard!")
end
```
