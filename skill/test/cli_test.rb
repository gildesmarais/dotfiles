# frozen_string_literal: true

require "fileutils"
require "yaml"
require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"

require_relative "../src/skill/filesystem"

class SkillCliTest < Minitest::Test
  Result = Struct.new(:output, :exitstatus)

  def setup
    @tmpdir = Dir.mktmpdir("skill-cli-test")
    @dotfiles_root = File.join(@tmpdir, "dotfiles")
    @project_root = File.join(@tmpdir, "project")
    @home_dir = File.join(@tmpdir, "home")
    @agents_skills_dir = File.join(@home_dir, ".agents", "skills")
    @script_path = File.join(@dotfiles_root, "scripts", "skill")
    @skill_root = File.join(@dotfiles_root, "skill")
    @skills_dir = File.join(@dotfiles_root, "agents", "skills")
    @cli_path = File.join(@skill_root, "src", "cli.rb")

    FileUtils.mkdir_p(File.dirname(@script_path))
    FileUtils.mkdir_p(@skills_dir)
    FileUtils.mkdir_p(@skill_root)
    FileUtils.mkdir_p(@home_dir)

    FileUtils.cp(File.expand_path("../../scripts/skill", __dir__), @script_path)
    FileUtils.cp_r(File.expand_path("../src", __dir__), @skill_root)
    FileUtils.chmod("+x", @script_path)

    FileUtils.mkdir_p(@project_root)
    system("git", "init", "-q", @project_root, exception: true)
    system("git", "-C", @project_root, "config", "user.name", "Test User", exception: true)
    system("git", "-C", @project_root, "config", "user.email", "test@example.com", exception: true)
  end

  def teardown
    FileUtils.rm_rf(@tmpdir)
  end

  def test_unknown_command_exits_with_explicit_error
    result = run_skill("wat")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "skill: unknown command: wat")
  end

  def test_list_ignores_hidden_store_directories
    create_store_skill(".hidden")
    create_store_skill("ruby-dev")

    result = run_skill("list")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "ruby-dev")
    refute_includes(result.output, ".hidden")
  end

  def test_promote_moves_agents_skill_into_store
    local_skill = File.join(@project_root, ".agents", "skills", "my-skill")
    FileUtils.mkdir_p(local_skill)
    File.write(File.join(local_skill, "SKILL.md"), "# My Skill\n")

    result = run_skill("promote", "my-skill")

    assert_equal(0, result.exitstatus)
    assert_match(%r{promoted my-skill -> .*/agents/skills/my-skill}, result.output)
    assert_includes(result.output, "run rcup")
    refute_includes(result.output, "linked ")
    refute_includes(result.output, "npx skills")
    assert(File.directory?(File.join(@skills_dir, "my-skill")))
    entry = File.join(@dotfiles_root, "claude", "skills", "my-skill")
    assert_equal("../../agents/skills/my-skill", File.readlink(entry))
    refute_path_exists(local_skill)
    refute_path_exists(File.join(@agents_skills_dir, "my-skill"))
  end

  def test_promote_rejects_legacy_codex_skills_path
    legacy_skill = File.join(@project_root, ".codex", "skills", "my-skill")
    FileUtils.mkdir_p(legacy_skill)
    File.write(File.join(legacy_skill, "SKILL.md"), "# Legacy\n")

    result = run_skill("promote", "my-skill")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "refusing to promote from deprecated .codex/skills/my-skill")
    assert(File.directory?(legacy_skill))
    refute_path_exists(File.join(@skills_dir, "my-skill"))
  end

  def test_promote_uses_custom_project_root
    custom_project = File.join(@tmpdir, "custom-project")
    local_skill = File.join(custom_project, ".agents", "skills", "my-skill")
    FileUtils.mkdir_p(local_skill)

    result = run_skill("--project", custom_project, "promote", "my-skill")

    assert_equal(0, result.exitstatus)
    assert(File.directory?(File.join(@skills_dir, "my-skill")))
    refute_path_exists(local_skill)
    assert_includes(result.output, "run rcup")
  end

  def test_rename_updates_store_and_hints_rcup
    create_store_skill("old-name")

    result = run_skill("rename", "old-name", "new-name")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "renamed old-name -> new-name")
    assert_includes(result.output, "run rcup")
    refute_includes(result.output, "linked ")
    refute_includes(result.output, "npx skills")
    assert(File.directory?(File.join(@skills_dir, "new-name")))
    refute_path_exists(File.join(@skills_dir, "old-name"))
  end

  def test_rename_raises_when_destination_exists_in_store
    create_store_skill("old-name")
    create_store_skill("new-name")

    result = run_skill("rename", "old-name", "new-name")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "destination already exists in dotfiles")
    assert(File.directory?(File.join(@skills_dir, "old-name")))
    assert(File.directory?(File.join(@skills_dir, "new-name")))
  end

  def test_cli_file_runs_when_executed_directly
    output, status = Open3.capture2e(
      { "HOME" => @home_dir },
      RbConfig.ruby,
      @cli_path,
      "help",
      chdir: @project_root
    )

    assert_equal(0, status.exitstatus)
    assert_includes(output, "Usage: skill")
    refute_includes(output, "sync")
    refute_match(/^\s+link\s/m, output)
    assert_includes(output, "doctor")
    assert_includes(output, "backfill")
  end

  def test_launcher_finds_cli_when_invoked_via_rcm_symlink
    install_dir = File.join(@home_dir, ".scripts")
    FileUtils.mkdir_p(install_dir)
    install_path = File.join(install_dir, "skill")
    FileUtils.ln_s(@script_path, install_path)

    result = run_skill_from(install_path, "help")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "Usage: skill")
    refute_match(/No such file or directory/, result.output)
  end

  def test_doctor_help_after_command_exits_zero
    result = run_skill("doctor", "--help")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "Usage: skill")
    refute_includes(result.output, "does not accept extra arguments")
    refute_includes(result.output, "Skill::ExitError")
  end

  def test_lint_help_lists_command
    result = run_skill("help")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "lint")
  end

  def test_lint_clean_fixture_exits_zero
    require "yaml"
    skill_body = <<~MD
      ---
      name: demo
      description: fixture router skill used by cli lint test
      ---

      # Demo

      ## Pick branch

      default

      ## Branch reference

      - none

      ## Handoff

      done

      ## Completion criteria

      | Branch | Done when |
      | ------ | --------- |
      | x | y |
    MD
    FileUtils.mkdir_p(File.join(@skills_dir, "demo"))
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), skill_body)
    FileUtils.mkdir_p(File.join(@dotfiles_root, "claude", "skills"))
    FileUtils.ln_s("../../agents/skills/demo", File.join(@dotfiles_root, "claude", "skills", "demo"))
    words = { "demo/SKILL.md" => skill_body.split(/\s+/).reject(&:empty?).size }
    File.write(
      File.join(@skills_dir, ".budgets.yml"),
      YAML.dump(
        "description_max_words" => 80,
        "line_cap" => 100,
        "words" => words,
        "pinned_headers" => {},
        "duplicate_owners" => []
      )
    )
    # eval suites are test data for `claude plugin eval`, not installed skill text
    FileUtils.mkdir_p(File.join(@skills_dir, "demo", "evals", "case", "graders"))
    File.write(File.join(@skills_dir, "demo", "evals", "case", "prompt.md"), "unbudgeted eval prompt\n")

    result = run_skill("lint")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "lint ok")
  end

  def test_lint_in_a_worktree_checks_that_worktree
    create_store_skill("demo")
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), "# Demo\n")
    File.write(File.join(@skills_dir, ".budgets.yml"), YAML.dump("words" => {}))
    git = ->(*args) { system("git", "-C", @dotfiles_root, *args, exception: true, out: File::NULL, err: File::NULL) }
    git.call("init", "-q")
    git.call("-c", "user.name=T", "-c", "user.email=t@example.com", "add", "-A")
    git.call("-c", "user.name=T", "-c", "user.email=t@example.com", "commit", "-q", "-m", "init")
    worktree = File.join(@tmpdir, "wt")
    git.call("worktree", "add", "-q", worktree)
    File.write(File.join(worktree, "agents", "skills", "demo", "SKILL.md"), "# Only in the worktree\n")

    in_main = run_skill_from(@script_path, "lint")
    in_worktree = Open3.capture2e({ "HOME" => @home_dir }, @script_path, "lint", chdir: worktree).first

    refute_includes(in_main.output, "Only in the worktree")
    assert_includes(in_worktree, File.join("demo", "SKILL.md"))
    refute_equal(in_main.output, in_worktree)
  end

  def test_lint_fails_without_budgets
    create_store_skill("demo")
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), "# Demo\n")

    result = run_skill("lint")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "missing budgets file")
  end

  def test_backfill_help_after_command_exits_zero
    result = run_skill("backfill", "-h")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "Usage: skill")
    refute_includes(result.output, "stored skill not found")
    refute_includes(result.output, "backfill requires exactly one skill name")
    refute_includes(result.output, "Skill::ExitError")
  end

  def test_doctor_all_ok_exits_zero
    create_store_skill("linked")
    store_file = File.join(@skills_dir, "linked", "SKILL.md")
    File.write(store_file, "# Linked\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "linked"))
    FileUtils.ln_s(store_file, File.join(@agents_skills_dir, "linked", "SKILL.md"))

    result = run_skill("doctor")

    assert_equal(0, result.exitstatus)
    assert_match(/^linked\s+ok$/m, result.output)
  end

  def test_doctor_mixed_union_exits_one
    create_store_skill("alpha")
    File.write(File.join(@skills_dir, "alpha", "SKILL.md"), "# A\n")

    FileUtils.mkdir_p(File.join(@agents_skills_dir, "beta"))
    File.write(File.join(@agents_skills_dir, "beta", "SKILL.md"), "# Home\n")

    create_store_skill("delta")
    File.write(File.join(@skills_dir, "delta", "SKILL.md"), "# Store\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "delta"))
    File.write(File.join(@agents_skills_dir, "delta", "SKILL.md"), "# Agent\n")

    FileUtils.mkdir_p(@agents_skills_dir)
    FileUtils.ln_s("missing", File.join(@agents_skills_dir, "gamma"))

    result = run_skill("doctor")

    assert_equal(1, result.exitstatus)
    lines = result.output.lines.map(&:chomp).reject(&:empty?)
    assert_equal(4, lines.length)
    lines.each { |line| assert_match(/^\S+\s+\S+$/, line) }
    status_offsets = lines.map { |line| line.index(/\S+\z/) }
    assert_equal([status_offsets.first], status_offsets.uniq, "status column should be aligned")
    assert_match(/^alpha\s+ok$/m, result.output)
    assert_match(/^beta\s+home-only$/m, result.output)
    assert_match(/^delta\s+drift$/m, result.output)
    assert_match(/^gamma\s+broken$/m, result.output)
  end

  def test_doctor_identical_real_files_ok
    create_store_skill("paired")
    File.write(File.join(@skills_dir, "paired", "SKILL.md"), "# Same\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "paired"))
    File.write(File.join(@agents_skills_dir, "paired", "SKILL.md"), "# Same\n")

    result = run_skill("doctor")

    assert_equal(0, result.exitstatus)
    assert_match(/^paired\s+ok$/m, result.output)
  end

  def test_doctor_pads_to_longest_name
    long_name = "improve-codebase-architecture"
    create_store_skill("grilling")
    File.write(File.join(@skills_dir, "grilling", "SKILL.md"), "# G\n")
    create_store_skill(long_name)
    File.write(File.join(@skills_dir, long_name, "SKILL.md"), "# L\n")

    result = run_skill("doctor")

    assert_equal(0, result.exitstatus)
    lines = result.output.lines.map(&:chomp).reject(&:empty?)
    status_offsets = lines.map { |line| line.index(/\S+\z/) }
    assert_equal([status_offsets.first], status_offsets.uniq, "status column should be aligned")
    assert_operator(status_offsets.first, :>=, long_name.length + 2)
    assert_match(/^grilling\s+ok$/m, result.output)
    assert_match(/^improve-codebase-architecture\s+ok$/m, result.output)
  end

  def test_doctor_empty_store_is_silent
    result = run_skill("doctor")

    assert_equal(0, result.exitstatus)
    assert_equal("", result.output)
  end

  def test_doctor_orphan_exits_one
    create_store_skill("linked")
    store_file = File.join(@skills_dir, "linked", "SKILL.md")
    File.write(store_file, "# Linked\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "linked", "reference"))
    FileUtils.ln_s(store_file, File.join(@agents_skills_dir, "linked", "SKILL.md"))
    FileUtils.ln_s(
      File.join(@skills_dir, "linked", "reference", "gone.md"),
      File.join(@agents_skills_dir, "linked", "reference", "gone.md")
    )

    result = run_skill("doctor")

    assert_equal(1, result.exitstatus)
    assert_match(/^linked\s+orphan$/m, result.output)
  end

  def test_doctor_reports_claude_root_orphan
    claude_home = install_claude_skill("ticket")
    FileUtils.mkdir_p(File.join(claude_home, "ticket", "reference"))
    FileUtils.ln_s(
      File.join(@dotfiles_root, "claude", "skills", "ticket", "reference", "gone.md"),
      File.join(claude_home, "ticket", "reference", "gone.md")
    )

    result = run_skill("doctor")

    assert_equal(1, result.exitstatus, result.output)
    assert_match(/^ticket\s+ok$/m, result.output)
    assert_match(/^claude:ticket\s+orphan$/m, result.output)
    assert_includes(result.output, "skill prune")
  end

  def test_doctor_healthy_claude_install_ok
    install_claude_skill("ticket")

    result = run_skill("doctor")

    assert_equal(0, result.exitstatus, result.output)
    assert_match(/^ticket\s+ok$/m, result.output)
    assert_match(/^claude:ticket\s+ok$/m, result.output)
    refute_includes(result.output, "skill prune")
  end

  def test_doctor_reports_claude_root_drift
    claude_home = install_claude_skill("ticket")
    install_claude_skill("grilling")
    install_claude_skill("alpha")
    %w[ticket grilling].each do |name|
      File.unlink(File.join(claude_home, name, "SKILL.md"))
      File.write(File.join(claude_home, name, "SKILL.md"), "# Edited\n")
    end

    result = run_skill("doctor")

    assert_equal(1, result.exitstatus, result.output)
    assert_match(/^claude:ticket\s+drift$/m, result.output)
    assert_match(/^claude:alpha\s+ok$/m, result.output)
    hint = format(Skill::Operations::CLAUDE_DRIFT_HINT, names: "claude:grilling, claude:ticket")
    assert_includes(result.output, hint)
    refute_includes(result.output, "backfill")
  end

  def test_doctor_agents_drift_has_no_claude_rcup_hint
    create_store_skill("delta")
    File.write(File.join(@skills_dir, "delta", "SKILL.md"), "# Store\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "delta"))
    File.write(File.join(@agents_skills_dir, "delta", "SKILL.md"), "# Agent\n")

    result = run_skill("doctor")

    assert_match(/^delta\s+drift$/m, result.output)
    refute_includes(result.output, "drift: copy local edits")
  end

  def test_prune_removes_orphan_links_and_empty_dirs
    create_store_skill("linked")
    store_file = File.join(@skills_dir, "linked", "SKILL.md")
    File.write(store_file, "# Linked\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "linked", "reference"))
    FileUtils.ln_s(store_file, File.join(@agents_skills_dir, "linked", "SKILL.md"))
    FileUtils.ln_s(
      File.join(@skills_dir, "linked", "reference", "gone.md"),
      File.join(@agents_skills_dir, "linked", "reference", "gone.md")
    )
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "dead"))
    FileUtils.ln_s(
      File.join(@skills_dir, "dead", "SKILL.md"),
      File.join(@agents_skills_dir, "dead", "SKILL.md")
    )
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "third-party"))
    File.write(File.join(@agents_skills_dir, "third-party", "SKILL.md"), "# Home\n")
    FileUtils.ln_s(
      File.join(@tmpdir, "elsewhere", "missing.md"),
      File.join(@agents_skills_dir, "third-party", "extra.md")
    )

    result = run_skill("prune")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "linked/reference/gone.md")
    assert_includes(result.output, "dead/SKILL.md")
    assert_includes(result.output, "pruned 2 orphan links")
    refute_path_exists(File.join(@agents_skills_dir, "linked", "reference"))
    assert(File.symlink?(File.join(@agents_skills_dir, "linked", "SKILL.md")))
    refute_path_exists(File.join(@agents_skills_dir, "dead"))
    assert(
      File.exist?(File.join(@agents_skills_dir, "third-party", "extra.md")) ||
        File.symlink?(File.join(@agents_skills_dir, "third-party", "extra.md"))
    )
    assert(File.symlink?(File.join(@agents_skills_dir, "third-party", "extra.md")))

    second = run_skill("prune")
    assert_equal(0, second.exitstatus)
    assert_includes(second.output, "no orphans to prune")
  end

  def test_prune_removes_orphan_links_under_claude_root
    claude_store = File.join(@dotfiles_root, "claude", "skills")
    claude_home = File.join(@home_dir, ".claude", "skills")
    create_store_skill("ticket")
    File.write(File.join(@skills_dir, "ticket", "SKILL.md"), "# Ticket\n")
    FileUtils.mkdir_p(claude_store)
    FileUtils.ln_s(File.join("..", "..", "agents", "skills", "ticket"), File.join(claude_store, "ticket"))

    FileUtils.mkdir_p(File.join(claude_home, "ticket"))
    FileUtils.ln_s(File.join(claude_store, "ticket", "SKILL.md"), File.join(claude_home, "ticket", "SKILL.md"))
    FileUtils.mkdir_p(File.join(claude_home, "jira-ticket", "reference"))
    %w[SKILL.md reference/challenge.md].each do |relative|
      FileUtils.ln_s(
        File.join(claude_store, "jira-ticket", relative),
        File.join(claude_home, "jira-ticket", relative)
      )
    end
    FileUtils.mkdir_p(File.join(claude_home, "foreign"))
    File.write(File.join(claude_home, "foreign", "SKILL.md"), "# Foreign\n")
    FileUtils.ln_s(File.join(@tmpdir, "elsewhere", "gone.md"), File.join(claude_home, "foreign", "extra.md"))

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "claude:jira-ticket/SKILL.md")
    assert_includes(result.output, "claude:jira-ticket/reference/challenge.md")
    assert_includes(result.output, "pruned 2 orphan links")
    refute_path_exists(File.join(claude_home, "jira-ticket"))
    assert(File.exist?(File.join(claude_home, "ticket", "SKILL.md")))
    assert(File.file?(File.join(claude_home, "foreign", "SKILL.md")))
    assert(File.symlink?(File.join(claude_home, "foreign", "extra.md")))

    second = run_skill("prune")
    assert_equal(0, second.exitstatus)
    assert_includes(second.output, "no orphans to prune")
  end

  def test_prune_keeps_live_relative_link_under_symlinked_install_root
    claude_home = symlink_claude_install_root
    FileUtils.mkdir_p(File.join(claude_home, "x"))
    live_target = File.join(@tmpdir, "deep", "dotfiles", "claude", "skills", "x", "f.md")
    FileUtils.mkdir_p(File.dirname(live_target))
    File.write(live_target, "live\n")
    link = File.join(claude_home, "x", "f.md")
    FileUtils.ln_s("../../../../dotfiles/claude/skills/x/f.md", link)
    assert(File.exist?(link), "fixture link must resolve")

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "no orphans to prune")
    assert(File.symlink?(link))
  end

  def test_prune_removes_relative_dangling_link_under_symlinked_install_root
    claude_home = symlink_claude_install_root
    FileUtils.mkdir_p(File.join(claude_home, "x"))
    File.write(File.join(claude_home, "x", "notes.md"), "mine\n")
    link = File.join(claude_home, "x", "gone.md")
    FileUtils.ln_s("../../../../../dotfiles/claude/skills/x/gone.md", link)

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "claude:x/gone.md")
    refute_path_exists(link)
    assert(File.file?(File.join(claude_home, "x", "notes.md")))
  end

  def test_prune_refuses_install_root_inside_store
    create_store_skill("x")
    link = File.join(@skills_dir, "x", "gone.md")
    FileUtils.ln_s(File.join(@skills_dir, "x", "missing.md"), link)
    FileUtils.mkdir_p(File.join(@home_dir, ".agents"))
    File.symlink(@skills_dir, @agents_skills_dir)

    result = run_skill("prune")

    assert_equal(1, result.exitstatus, result.output)
    assert_includes(result.output, "refusing to prune")
    assert_includes(result.output, @agents_skills_dir)
    assert(File.symlink?(link), "in-store link must survive")

    doctor = run_skill("doctor")
    assert_equal(1, doctor.exitstatus, doctor.output)
    refute_match(/orphan/, doctor.output)
    assert_match(/^#{Regexp.escape(@agents_skills_dir)}\s+overlap$/m, doctor.output)
  end

  def test_prune_refuses_install_root_containing_store
    create_store_skill("x")
    link = File.join(@skills_dir, "x", "gone.md")
    FileUtils.ln_s(File.join(@skills_dir, "x", "missing.md"), link)
    claude_home = File.join(@home_dir, ".claude", "skills")
    FileUtils.mkdir_p(File.dirname(claude_home))
    File.symlink(@dotfiles_root, claude_home)

    result = run_skill("prune")

    assert_equal(1, result.exitstatus, result.output)
    assert_includes(
      result.output,
      "refusing to prune: #{claude_home} overlaps the skill store; make it a real directory and rerun rcup"
    )
    assert(File.symlink?(link), "in-store link must survive")
  end

  def test_doctor_reports_install_root_containing_store
    create_store_skill("x")
    FileUtils.mkdir_p(File.join(@home_dir, ".agents"))
    File.symlink(File.join(@dotfiles_root, "agents"), @agents_skills_dir)

    result = run_skill("doctor")

    assert_equal(1, result.exitstatus, result.output)
    assert_match(/^#{Regexp.escape(@agents_skills_dir)}\s+overlap$/m, result.output)
    refute_match(/^x\s/m, result.output)
    assert_includes(
      result.output,
      "#{@agents_skills_dir} overlaps the skill store; make it a real directory and rerun rcup"
    )
  end

  def test_prune_runs_under_install_root_with_store_prefix_name
    create_store_skill("linked")
    sibling = "#{@skills_dir}-local"
    FileUtils.mkdir_p(File.join(sibling, "linked"))
    gone = File.join(sibling, "linked", "gone.md")
    FileUtils.ln_s(File.join(@skills_dir, "linked", "gone.md"), gone)
    FileUtils.mkdir_p(File.join(@home_dir, ".agents"))
    File.symlink(sibling, @agents_skills_dir)

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    refute_includes(result.output, "refusing to prune")
    assert_includes(result.output, "linked/gone.md")
    refute_path_exists(gone)
  end

  def test_prune_keeps_symlinked_directories_beside_an_orphan
    claude_home = File.join(@home_dir, ".claude", "skills")
    skill = File.join(claude_home, "x")
    FileUtils.mkdir_p([skill, File.join(@tmpdir, "emptydir"), File.join(@tmpdir, "fulldir")])
    File.write(File.join(@tmpdir, "fulldir", "a.md"), "a\n")
    FileUtils.ln_s(File.join(@dotfiles_root, "claude", "skills", "x", "gone.md"), File.join(skill, "gone.md"))
    FileUtils.ln_s(File.join(@tmpdir, "emptydir"), File.join(skill, "empty-link"))
    FileUtils.ln_s(File.join(@tmpdir, "fulldir"), File.join(skill, "full-link"))

    2.times do
      result = run_skill("prune")
      assert_equal(0, result.exitstatus, result.output)
    end
    refute_path_exists(File.join(skill, "gone.md"))
    assert(File.symlink?(File.join(skill, "empty-link")))
    assert(File.symlink?(File.join(skill, "full-link")))
    assert(File.directory?(File.join(@tmpdir, "emptydir")))
  end

  def test_prune_keeps_user_made_and_hidden_empty_directories
    skill = File.join(@home_dir, ".claude", "skills", "x")
    FileUtils.mkdir_p([File.join(skill, ".keep"), File.join(skill, "notes"), File.join(skill, "reference")])
    FileUtils.ln_s(
      File.join(@dotfiles_root, "claude", "skills", "x", "reference", "gone.md"),
      File.join(skill, "reference", "gone.md")
    )
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "y", "drafts"))
    FileUtils.ln_s(File.join(@skills_dir, "y", "gone.md"), File.join(@agents_skills_dir, "y", "gone.md"))

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "pruned 2 orphan links")
    refute_path_exists(File.join(skill, "reference"))
    assert(File.directory?(File.join(skill, ".keep")))
    assert(File.directory?(File.join(skill, "notes")))
    assert(File.directory?(File.join(@agents_skills_dir, "y", "drafts")))
  end

  def test_prune_removes_emptied_parents_up_to_the_skill_dir
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "z", "a", "b"))
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "w", "deep", "er"))
    File.write(File.join(@agents_skills_dir, "w", "keep.md"), "keep\n")
    {
      "z" => "a/b/gone.md",
      "w" => "deep/er/gone.md"
    }.each do |name, relative|
      FileUtils.ln_s(File.join(@skills_dir, name, relative), File.join(@agents_skills_dir, name, relative))
    end

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    refute_path_exists(File.join(@agents_skills_dir, "z"))
    refute_path_exists(File.join(@agents_skills_dir, "w", "deep"))
    assert(File.file?(File.join(@agents_skills_dir, "w", "keep.md")))
    assert(File.directory?(@agents_skills_dir))
  end

  def test_prune_removes_install_left_by_stale_claude_entry_after_rename
    claude_home = install_claude_skill("old")
    FileUtils.mv(File.join(@skills_dir, "old"), File.join(@skills_dir, "new"))
    assert(File.symlink?(File.join(@dotfiles_root, "claude", "skills", "old")), "stale entry stays")

    doctor = run_skill("doctor")
    assert_match(/^claude:old\s+orphan$/m, doctor.output)

    result = run_skill("prune")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "claude:old/SKILL.md")
    refute_path_exists(File.join(claude_home, "old"))
    assert(File.symlink?(File.join(@dotfiles_root, "claude", "skills", "old")), "prune never touches the repo")
  end

  def test_backfill_copies_drifted_files_and_preserves_store_only
    create_store_skill("drifted")
    File.write(File.join(@skills_dir, "drifted", "SKILL.md"), "# Store\n")
    File.write(File.join(@skills_dir, "drifted", "keep.md"), "keep\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "drifted"))
    File.write(File.join(@agents_skills_dir, "drifted", "SKILL.md"), "# Agent\n")
    File.write(File.join(@agents_skills_dir, "drifted", "extra.md"), "new\n")
    agent_skill_before = File.read(File.join(@agents_skills_dir, "drifted", "SKILL.md"))

    result = run_skill("backfill", "drifted")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "SKILL.md")
    assert_includes(result.output, "extra.md")
    assert_includes(result.output, "run rcup")
    assert_equal("# Agent\n", File.read(File.join(@skills_dir, "drifted", "SKILL.md")))
    assert_equal("new\n", File.read(File.join(@skills_dir, "drifted", "extra.md")))
    assert_equal("keep\n", File.read(File.join(@skills_dir, "drifted", "keep.md")))
    assert_equal(agent_skill_before, File.read(File.join(@agents_skills_dir, "drifted", "SKILL.md")))
  end

  def test_backfill_refuses_home_only
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "third-party"))
    File.write(File.join(@agents_skills_dir, "third-party", "SKILL.md"), "# Home\n")

    result = run_skill("backfill", "third-party")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "refusing to backfill home-only skill: third-party")
  end

  def test_backfill_refuses_broken
    create_store_skill("broken")
    FileUtils.mkdir_p(@agents_skills_dir)
    FileUtils.ln_s("missing", File.join(@agents_skills_dir, "broken"))

    result = run_skill("backfill", "broken")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "refusing to backfill broken agent path: broken")
  end

  def test_backfill_refuses_when_no_drift
    create_store_skill("paired")
    File.write(File.join(@skills_dir, "paired", "SKILL.md"), "# Same\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "paired"))
    File.write(File.join(@agents_skills_dir, "paired", "SKILL.md"), "# Same\n")

    result = run_skill("backfill", "paired")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "no real-file drift for paired")
  end

  def test_backfill_refuses_missing_store_skill
    result = run_skill("backfill", "missing")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "stored skill not found:")
  end

  def test_backfill_refuses_type_clash
    create_store_skill("clash")
    FileUtils.mkdir_p(File.join(@skills_dir, "clash", "nested"))
    File.write(File.join(@skills_dir, "clash", "nested", "keep.md"), "dir\n")
    FileUtils.mkdir_p(File.join(@agents_skills_dir, "clash"))
    File.write(File.join(@agents_skills_dir, "clash", "nested"), "file\n")

    result = run_skill("backfill", "clash")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "refusing to backfill over non-file store path:")
    assert(File.directory?(File.join(@skills_dir, "clash", "nested")))
    assert_equal("dir\n", File.read(File.join(@skills_dir, "clash", "nested", "keep.md")))
  end

  def test_backfill_requires_exactly_one_name
    result = run_skill("backfill")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "backfill requires exactly one skill name")
  end

  def test_project_lint_discovers_agents_then_claude_store_and_reports_missing
    result = run_skill("--project", @project_root, "lint")
    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "no project skill store")

    write_project_skill(".claude", "note", "# Note\n\nplain\n")
    result = run_skill("--project", @project_root, "lint")
    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "lint ok")

    write_project_skill(".claude", "note", "word\n" * 101)
    assert_equal(1, run_skill("--project", @project_root, "lint").exitstatus, ".claude store is linted")

    write_project_skill(".agents", "other", "# Other\n")
    result = run_skill("--project", @project_root, "lint")
    assert_equal(1, result.exitstatus, "both stores are linted")
    assert_includes(result.output, ".claude/skills: note/SKILL.md: 101 lines exceeds hard cap of 100")
    refute_includes(result.output, ".agents/skills:")
  end

  def test_project_lint_walks_symlinked_store_root
    external = File.join(@tmpdir, "external")
    FileUtils.mkdir_p(File.join(external, "note"))
    File.write(File.join(external, "note", "SKILL.md"), "word\n" * 101)
    FileUtils.mkdir_p(File.join(@project_root, ".claude"))
    File.symlink(external, File.join(@project_root, ".claude", "skills"))

    result = run_skill("--project", @project_root, "lint", "--measure")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "note/SKILL.md: 101 lines exceeds hard cap of 100")
    assert_includes(result.output, "router files=1 words=101")
  end

  def test_project_lint_treats_symlinked_twin_stores_as_one
    write_project_skill(".claude", "note", "# Note\n\nplain\n")
    FileUtils.mkdir_p(File.join(@project_root, ".agents"))
    File.symlink(File.join(@project_root, ".claude", "skills"), File.join(@project_root, ".agents", "skills"))

    result = run_skill("--project", @project_root, "lint", "--measure")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "router files=1")
    refute_includes(result.output, ".agents/skills router")
  end

  def test_project_lint_measures_both_stores_and_context_line
    write_project_skill(".agents", "note", "# Note\n\none two\n")
    write_project_skill(".claude", "side", "# Side\n")
    File.write(File.join(@project_root, "AGENTS.md"), "a b c\nd e\n")
    File.write(File.join(@project_root, "CONTEXT.md"), "f\n")
    File.symlink("AGENTS.md", File.join(@project_root, "CLAUDE.md"))

    result = run_skill("--project", @project_root, "lint", "--measure")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, ".agents/skills router files=1 words=4 lines=3\n")
    assert_includes(result.output, ".claude/skills router files=1 words=2 lines=1\n")
    assert_includes(result.output, "context files=2 words=6 lines=3\n")
  end

  def test_measure_context_line_is_project_mode_only_and_always_present_there
    write_project_skill(".agents", "note", "# Note\n")
    result = run_skill("--project", @project_root, "lint", "--measure")
    assert_includes(result.output, "context files=0 words=0 lines=0\n")

    create_store_skill("demo")
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), "# Demo\n")
    File.write(File.join(@skills_dir, ".budgets.yml"), YAML.dump("words" => { "demo/SKILL.md" => 9 }))
    refute_includes(run_skill("lint", "--measure").output, "context")
  end

  def test_project_lint_accepts_links_to_existing_files_inside_project_root
    File.write(File.join(@project_root, "AGENTS.md"), "owner\n")
    File.write(File.join(@tmpdir, "outside.md"), "outside\n")
    write_project_skill(".agents", "note", "# Note\n\n[a](../../../AGENTS.md) [m](../../../MISSING.md) " \
                                          "[o](../../../../outside.md) [e](../../../../../../../../../etc/hosts.md)\n")

    result = run_skill("--project", @project_root, "lint")

    assert_equal(1, result.exitstatus)
    refute_includes(result.output, "-> ../../../AGENTS.md")
    assert_includes(result.output, "broken link -> ../../../MISSING.md")
    assert_includes(result.output, "broken link -> ../../../../outside.md")
    assert_includes(result.output, "broken link -> ../../../../../../../../../etc/hosts.md")
  end

  def test_lint_rejects_unknown_option_and_since_without_argument
    write_project_skill(".agents", "note", "# Note\n")

    result = run_skill("--project", @project_root, "lint", "--bogus")
    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "invalid option: --bogus")

    result = run_skill("--project", @project_root, "lint", "--since")
    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "missing argument: --since")
  end

  def test_project_lint_skips_ratchet_without_local_budgets_and_applies_with_them
    write_project_skill(".agents", "note", "# Note\n\nsome words here\n")

    assert_equal(0, run_skill("--project", @project_root, "lint").exitstatus)

    budgets = File.join(@project_root, ".agents", "skills", ".budgets.yml")
    File.write(budgets, YAML.dump("words" => { "note/SKILL.md" => 1 }))
    result = run_skill("--project", @project_root, "lint")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "exceeds budget 1")
  end

  def test_lint_measure_prints_one_line_per_surface
    body = "---\nname: note\ndescription: one two three\n---\n\n# Note\n\nbody words\n[r](reference/a.md)\n"
    write_project_skill(".agents", "note", body)
    write_project_skill(".agents", "note/reference", "a b c d\n", file: "a.md")

    result = run_skill("--project", @project_root, "lint", "--measure")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "catalog files=1 words=3 lines=1\n")
    assert_includes(result.output, "router files=1 words=5 lines=5\n")
    assert_includes(result.output, "branch files=1 words=4 lines=1\n")
    assert_operator(result.output.index("branch files"), :<, result.output.index("lint ok"))
  end

  def test_lint_since_reports_orphaned_dropped_identifier_only
    write_project_skill(".agents", "note", "# Note\n\nUse `gone-id` and `kept-id` and `moved-id`.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_project_skill(".agents", "note", "# Note\n\nNothing here.\n")
    File.write(File.join(@project_root, "AGENTS.md"), "Owns `kept-id`.\n")
    write_project_skill(".agents", "other", "See `moved-id`.\n")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: gone-id (note/SKILL.md)")
    refute_includes(result.output, "kept-id")
    refute_includes(result.output, "moved-id")
  end

  def test_lint_since_ref_predating_the_store_is_ok
    File.write(File.join(@project_root, "README"), "x\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "empty")
    write_project_skill(".agents", "note", "# Note\n\nUse `new-id`.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "store")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD~1")

    assert_equal(0, result.exitstatus)
    assert_includes(result.output, "lint ok")
  end

  def test_lint_since_reads_non_ascii_paths
    write_project_skill(".agents", "né", "# N\n\n`unicode-id`\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_project_skill(".agents", "né", "# N\n\nx\n")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: unicode-id (")
  end

  def test_lint_since_ownership_is_a_token_match
    write_project_skill(".agents", "note", "# Note\n\nUse `dev` and `$dev` and `make up`.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_project_skill(".agents", "note", "# Note\n\nSee `devops`; make up later.\n")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: dev (note/SKILL.md)")
    assert_includes(result.output, "dropped: $dev (note/SKILL.md)")
    refute_includes(result.output, "make up")
  end

  def test_lint_since_checks_both_stores_and_root_docs
    write_project_skill(".agents", "note", "# Note\n\n`agents-id`\n")
    write_project_skill(".claude", "side", "# Side\n\n`claude-id`\n")
    File.write(File.join(@project_root, "AGENTS.md"), "`root-id` `kept-id`\n")
    File.write(File.join(@project_root, "CONTEXT.md"), "`ctx-id`\n")
    File.symlink("AGENTS.md", File.join(@project_root, "CLAUDE.md"))
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_project_skill(".agents", "note", "# Note\n\n`kept-id`\n")
    write_project_skill(".claude", "side", "# Side\n")
    File.write(File.join(@project_root, "AGENTS.md"), "x\n")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, ".agents/skills: dropped: agents-id (note/SKILL.md)")
    assert_includes(result.output, ".claude/skills: dropped: claude-id (side/SKILL.md)")
    assert_includes(result.output, "dropped: root-id (AGENTS.md)")
    refute_includes(result.output, "kept-id")
    refute_includes(result.output, "ctx-id")
    refute_includes(result.output, "(CLAUDE.md)")
  end

  def test_default_lint_since_consults_dotfiles_root_docs_not_cwd_git_root
    system("git", "init", "-q", @dotfiles_root, exception: true)
    system("git", "-C", @dotfiles_root, "config", "user.name", "Test User", exception: true)
    system("git", "-C", @dotfiles_root, "config", "user.email", "test@example.com", exception: true)
    create_store_skill("demo")
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), "# Demo\n\n`owned-id` `lost-id`\n")
    File.write(File.join(@skills_dir, ".budgets.yml"), YAML.dump("words" => { "demo/SKILL.md" => 9 }))
    system("git", "-C", @dotfiles_root, "add", "-A", exception: true)
    system("git", "-C", @dotfiles_root, "commit", "-q", "-m", "base", exception: true)
    File.write(File.join(@skills_dir, "demo", "SKILL.md"), "# Demo\n")
    File.write(File.join(@dotfiles_root, "AGENTS.md"), "Owns `owned-id`.\n")
    File.write(File.join(@project_root, "AGENTS.md"), "Owns `lost-id`.\n")

    result = run_skill("lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: lost-id (demo/SKILL.md)")
    refute_includes(result.output, "owned-id")
  end

  def test_lint_since_diffs_stores_present_at_ref_even_when_removed_or_symlinked
    write_project_skill(".agents", "a", "# A\n\n`a-id`\n")
    write_project_skill(".claude", "c", "# C\n\n`c-id` `c-kept`\n")
    File.write(File.join(@project_root, "AGENTS.md"), "Owns `c-kept`.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")

    FileUtils.rm_rf(File.join(@project_root, ".claude", "skills"))
    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")
    assert_equal(1, result.exitstatus, "deleted store")
    assert_includes(result.output, "dropped: c-id (c/SKILL.md)")
    refute_includes(result.output, "c-kept")

    FileUtils.rm_rf(File.join(@project_root, ".claude"))
    FileUtils.mkdir_p(File.join(@project_root, ".claude"))
    File.symlink("../.agents/skills", File.join(@project_root, ".claude", "skills"))
    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")
    assert_equal(1, result.exitstatus, "store replaced by a symlink")
    assert_includes(result.output, "dropped: c-id (c/SKILL.md)")
    refute_includes(result.output, "c-kept")
  end

  def test_lint_since_diffs_the_directory_a_symlinked_store_points_to
    FileUtils.mkdir_p(File.join(@project_root, ".agents"))
    write_skill_at("skills", "`keep-me` `drop-me`")
    File.symlink("../skills", File.join(@project_root, ".agents", "skills"))
    File.write(File.join(@project_root, "AGENTS.md"), "# A\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_skill_at("skills", "`keep-me`")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: drop-me (a/SKILL.md)")
    assert_equal(1, result.output.scan("drop-me").size)
  end

  def test_lint_since_diffs_a_store_under_a_symlinked_parent_directory
    write_skill_at("agents/skills", "`keep-me` `drop-me`")
    File.symlink("agents", File.join(@project_root, ".agents"))
    File.write(File.join(@project_root, "AGENTS.md"), "# A\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_skill_at("agents/skills", "`keep-me`")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: drop-me (a/SKILL.md)")
  end

  def write_skill_at(root, body)
    write_project_skill(root.sub(%r{/?skills\z}, ""), "a", "# A\n\n#{body}\n")
  end

  def test_project_links_that_leave_and_reenter_the_store_join_the_link_graph
    write_project_skill(".agents", "a", "# A\n\n[b](../../skills/b/SKILL.md)\n")
    write_project_skill(".agents", "b", "# B\n\n[a](../../skills/a/SKILL.md)\n")

    result = run_skill("--project", @project_root, "lint")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "a/SKILL.md: router-to-router link -> b/SKILL.md")
    assert_includes(result.output, "b/SKILL.md: router-to-router link -> a/SKILL.md")
    assert_includes(result.output, "cycle: a/SKILL.md -> b/SKILL.md -> a/SKILL.md")
    refute_includes(result.output, "broken link")
  end

  def test_lint_since_ownership_covers_ids_with_non_word_edges
    write_project_skill(".agents", "note", "# Note\n\nSpans `agents/skills/` and `.md` and `dev`.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")
    write_project_skill(".agents", "note", "# Note\n\nEdit agents/skills/note/SKILL.md files; see devops.\n")

    result = run_skill("--project", @project_root, "lint", "--since", "HEAD")

    assert_equal(1, result.exitstatus)
    assert_includes(result.output, "dropped: dev (note/SKILL.md)")
    refute_includes(result.output, "dropped: .md")
    refute_includes(result.output, "dropped: agents/skills/")
  end

  def test_lint_measure_since_survive_c_locale_with_non_ascii_text
    body = "---\nname: note\ndescription: caf\u00e9 r\u00e9sum\u00e9\n---\n\n`d\u00e9j\u00e0-id` \u2014 ok\n"
    write_project_skill(".agents", "note", body)
    File.write(File.join(@project_root, "AGENTS.md"), "Owns `d\u00e9j\u00e0-id` \u2014 caf\u00e9.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")

    result = run_skill_env({ "LC_ALL" => "C" }, "--project", @project_root, "lint", "--measure", "--since", "HEAD")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "context files=1")
    assert_includes(result.output, "lint ok")
  end

  def test_lint_measure_since_survive_c_locale_with_non_ascii_only_in_root_docs
    write_project_skill(".agents", "note", "# Note\n\n`plain-id`\n")
    File.write(File.join(@project_root, "AGENTS.md"), "Owns `plain-id` — café.\n")
    git_project("add", "-A")
    git_project("commit", "-q", "-m", "base")

    result = run_skill_env({ "LC_ALL" => "C" }, "--project", @project_root, "lint", "--measure", "--since", "HEAD")

    assert_equal(0, result.exitstatus, result.output)
    assert_includes(result.output, "lint ok")
  end

  private

  def write_project_skill(root, name, body, file: "SKILL.md")
    dir = File.join(@project_root, root, "skills", name)
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, file), body)
  end

  def git_project(*args)
    system("git", "-C", @project_root, *args, exception: true)
  end

  def run_skill(*args)
    run_skill_from(@script_path, *args)
  end

  def run_skill_env(env, *args)
    run_skill_from(@script_path, *args, env: env)
  end

  def run_skill_from(script_path, *args, env: {})
    output, status = Open3.capture2e(
      { "HOME" => @home_dir }.merge(env),
      script_path,
      *args,
      chdir: @project_root
    )

    Result.new(output, status.exitstatus)
  end

  # Store skill with its claude/skills entry and an rcup-style link install
  # under ~/.claude/skills; returns the claude install root.
  def install_claude_skill(name)
    create_store_skill(name)
    File.write(File.join(@skills_dir, name, "SKILL.md"), "# #{name}\n")
    claude_store = File.join(@dotfiles_root, "claude", "skills")
    FileUtils.mkdir_p(claude_store)
    FileUtils.ln_s(File.join("..", "..", "agents", "skills", name), File.join(claude_store, name))
    claude_home = File.join(@home_dir, ".claude", "skills")
    FileUtils.mkdir_p(File.join(claude_home, name))
    FileUtils.ln_s(File.join(claude_store, name, "SKILL.md"), File.join(claude_home, name, "SKILL.md"))
    claude_home
  end

  # ~/.claude as a symlink to a deeper real directory, so a relative link
  # resolves differently lexically than the OS resolves it; returns the
  # lexical ~/.claude/skills.
  def symlink_claude_install_root
    real = File.join(@tmpdir, "deep", "a", "claude")
    FileUtils.mkdir_p(File.join(real, "skills"))
    File.symlink(real, File.join(@home_dir, ".claude"))
    File.join(@home_dir, ".claude", "skills")
  end

  def create_store_skill(name)
    FileUtils.mkdir_p(File.join(@skills_dir, name))
  end

  def refute_path_exists(path)
    refute(File.exist?(path) || File.symlink?(path), "Expected #{path} to be absent")
  end
end
