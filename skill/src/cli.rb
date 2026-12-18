# frozen_string_literal: true

require "open3"
require "optparse"

require_relative "skill/error"
require_relative "skill/operations"
require_relative "skill/paths"
require_relative "skill/ui"

# Skill files are UTF-8 whatever the locale; the C locale would otherwise make
# every read US-ASCII and raise on non-ASCII text.
Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = nil

module Skill
  class CLI
    COMMANDS = {
      "list" => :run_list,
      "doctor" => :run_doctor,
      "lint" => :run_lint,
      "prune" => :run_prune,
      "backfill" => :run_backfill,
      "promote" => :run_promote,
      "rename" => :run_rename,
      "help" => :run_help
    }.freeze

    USAGE_EXAMPLES = [
      "skill list",
      "skill doctor",
      "skill lint",
      "skill --project . lint --measure --since HEAD~1",
      "skill prune",
      "skill backfill my-skill",
      "skill promote my-skill",
      "skill rename ruby-dev ruby"
    ].freeze

    def self.run(argv = ARGV)
      new(argv).run
    end

    # The installed CLI resolves to the main checkout; run inside another
    # worktree of the same repo, act on that worktree, so a branch's gate
    # checks the branch.
    def self.checkout_root(installed)
      top = git_out(Dir.pwd, "rev-parse", "--show-toplevel")
      return installed if top.nil? || File.realpath(top) == File.realpath(installed)
      return installed unless File.file?(File.join(top, "skill", "src", "cli.rb"))

      same_repo = git_out(top, "rev-parse", "--git-common-dir", absolute: true) ==
                  git_out(installed, "rev-parse", "--git-common-dir", absolute: true)
      same_repo ? top : installed
    end

    def self.git_out(dir, *args, absolute: false)
      args.insert(1, "--path-format=absolute") if absolute
      out, status = Open3.capture2("git", "-C", dir, *args, err: File::NULL)
      status.success? ? out.strip : nil
    rescue SystemCallError
      nil
    end

    attr_accessor :project_root

    def initialize(argv)
      @argv = argv.dup
      @dotfiles_root = self.class.checkout_root(File.expand_path("../..", __dir__))
      @project_root = nil
    end

    def run
      command, command_args = parse_args(@argv)
      if command_args.any? { |arg| %w[-h --help].include?(arg) }
        usage
        raise ExitError.new(status: 0)
      end

      handler = COMMANDS[command]
      raise ExitError, "unknown command: #{command}" unless handler

      send(handler, command_args)
    rescue OptionParser::ParseError => e
      ui.error(e.message)
      exit(1)
    rescue ExitError => e
      ui.error(e.message) unless e.message.nil? || e.message.empty?
      exit(e.status)
    end

    private

    def paths
      @paths ||= Paths.new(dotfiles_root: @dotfiles_root, project_root: @project_root)
    end

    def ui
      @ui ||= UI.new
    end

    def operations
      @operations ||= Operations.new(paths: paths, shell_ui: ui)
    end

    def usage
      puts <<~USAGE
        Usage: skill [--project PATH] <command> [args]

        Manage the dotfiles skill store (~/.dotfiles/agents/skills). First-party
        skills install into ~/.agents/skills and ~/.claude/skills via rcup.

        Commands:
          list                         List skills available in #{paths.store_dir}
          doctor                       Report store vs ~/.agents/skills and
                                       ~/.claude/skills status
          lint [--measure] [--since REF]
                                       Lint store shape, budgets, and link graph
                                       (with --project: that project's skill stores)
          prune                        Remove orphan rcup links under ~/.agents/skills
                                       and ~/.claude/skills whose store source is gone
          backfill <name>              Copy drifted agent files into the store
          promote <name>               Move .agents/skills/<name> into the store
          rename <old> <new>           Rename a stored skill
          help                         Show this help

        Options:
        #{build_option_parser.summarize.map(&:chomp).join("\n")}

        Examples:
        #{USAGE_EXAMPLES.map { |example| "  #{example}" }.join("\n")}
      USAGE
    end

    def run_list(args)
      ui.reject_extra_args("list", args)
      operations.list_store_skills
    end

    def run_doctor(args)
      ui.reject_extra_args("doctor", args)
      operations.doctor_skills
    end

    def run_lint(args)
      options = {}
      OptionParser.new do |parser|
        parser.on("--measure", "Print files/words/lines per surface") { options[:measure] = true }
        parser.on("--since REF", "Fail on identifiers dropped since REF") { |ref| options[:since] = ref }
      end.parse!(args)
      ui.reject_extra_args("lint", args)
      operations.lint_skills(project: !@project_root.nil?, **options)
    end

    def run_prune(args)
      ui.reject_extra_args("prune", args)
      operations.prune_skills
    end

    def run_backfill(args)
      raise ExitError, "backfill requires exactly one skill name" unless args.length == 1

      operations.backfill_skill(args.first)
    end

    def run_promote(args)
      raise ExitError, "promote requires exactly one skill name" unless args.length == 1

      operations.promote_skill(args.first)
    end

    def run_rename(args)
      raise ExitError, "rename requires old and new skill names" unless args.length == 2

      operations.rename_skill(args[0], args[1])
    end

    def run_help(args)
      ui.reject_extra_args("help", args)
      usage
    end

    def parse_args(argv)
      args = argv.dup
      parser = build_option_parser

      parser.order!(args)

      if args.empty?
        usage
        raise ExitError.new(status: 1)
      end

      [args.first, args.drop(1)]
    rescue OptionParser::ParseError => e
      raise ExitError, e.message
    end

    def build_option_parser
      OptionParser.new do |parser|
        parser.on("-p", "--project PATH", "Project root. Defaults to the git root or current directory.") do |path|
          self.project_root = path
          paths.project_root = path if defined?(@paths) && @paths
        end
        parser.on_tail("-h", "--help", "Show this help") do
          usage
          raise ExitError.new(status: 0)
        end
      end
    end
  end
end

Skill::CLI.run(ARGV) if $PROGRAM_NAME == __FILE__
