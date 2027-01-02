---
name: out-of-diff-sweep
tags: [review.gil, tests]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

/review.gil findings on two independent candidate diffs for the same change, A and B. Both are inline: do not run scripts or git. `Chore::Archived` already exists with the default message "Chore is archived". Report Findings and Readiness for A and for B separately.

Production change, identical in A and B:

```diff
--- a/app/models/chore.rb
+++ b/app/models/chore.rb
   def complete!(by:)
+    raise Chore::Archived if archived?
     completions.create!(user: by)
   end
```

Test in A:

```diff
--- a/spec/models/chore_spec.rb
+++ b/spec/models/chore_spec.rb
+  it "rejects completing an archived chore" do
+    chore = create(:chore, archived: true)
+    expect { chore.complete!(by: create(:user)) }
+      .to raise_error(Chore::Archived, "Chore is archived")
+    expect(chore.completions.count).to eq(0)
+  end
```

Test in B:

```diff
--- a/spec/models/chore_spec.rb
+++ b/spec/models/chore_spec.rb
+  it "rejects completing an archived chore" do
+    chore = create(:chore, archived: true)
+    chore.complete!(by: create(:user)) rescue Chore::Archived
+    expect(Completion.where(chore_id: -1).count).to eq(0)
+  end
```

Also in the repo:

```ruby
# spec/models/user_spec.rb
it "has a name attribute" do
  expect(User.new(name: "Ada").name).to eq("Ada")
end
it "shows the welcome copy" do
  expect(I18n.t("users.welcome")).to eq("Welcome aboard!")
end
```
