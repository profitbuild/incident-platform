# ============================================================
# shellcheck of every tracked .sh file and of every composite action's run steps (backlog #0-149).
#
# Until #0-149 CI ran shellcheck only through actionlint, on the workflows' own `run:` blocks: actionlint
# reads no .sh file and does not lint a composite action's steps, so the CI checks and their tests
# (.github/scripts/), the autopilot's gates (plugins/autopilot/scripts/) and the agents' hooks (plugins/autopilot/hooks/, the shell
# guards of #0-130/#0-132) were never checked. This runs the pinned shellcheck of the lint-workflows job on
# both, and fails on any finding:
#
#   1. every file `git ls-files '*.sh' 'plugins/autopilot/bin/*'` lists: the plugin's bin/ holds executables named
#      without the extension, as a command is (backlog #0-349 step 5a); every file there is read as a shell script,
#      so one in another language must go elsewhere or be named here. (mvnw is not one: it is Apache's, checked by its SHA-256,
#      ADR-0031), with --external-sources and --source-path=SCRIPTDIR, so a library a script sources is
#      read with it rather than reported as not followed (SC1091);
#   2. every `run:` step of a composite action under .github/actions/ whose shell is bash or sh, its
#      `${{ … }}` expressions replaced by as many underscores (actionlint does the same for the workflows),
#      each finding reported at its line in action.yml.
#
# Every severity counts, notes and style included: SC2086 (a variable unquoted, split and globbed) is a note,
# and it is the one that matters most in the guards. A finding that is meant is disabled where it is, with
# its reason on the line above (`# shellcheck disable=SC… `), never by a global exclude: --norc, so a
# .shellcheckrc anywhere in the repository (no protected path, and shellcheck looks for one upwards from
# every script) cannot turn a check off.
#
# What it does not see, left to review: a shell script without the .sh extension outside the plugin's bin/, a step in a shell other
# than bash or sh (skipped, and counted in the summary), what a workflow's `run:` block calls besides
# itself (actionlint lints the block; the script it calls is linted here only if it is a tracked .sh file),
# and a composite action anywhere but .github/actions/<name>/action.y(a)ml (one level: deeper, or elsewhere,
# its steps are not read; every local action is there today).
#
# The scripts are checked in batches, one per processor (SHELLCHECK_JOBS=<n> to choose), each a shellcheck of its own in
# a thread (backlog #0-343): one call over all of them took ~26 s of Lint Workflows on one of the runner's four cores.
# --external-sources reads what a script sources in every batch, so a finding does not depend on the split; the findings
# are sorted by file, line, column and code (one call's own order is shellcheck's, not the list's), so the report does
# not depend on it either.
#
# A shellcheck that cannot run, a file that cannot be read and an action that is not YAML all fail the check.
# Usage: ruby check-shell.rb <shellcheck> [<repository root>] (CI: lint-workflows, after its own cases in
# test-check-shell.sh). Runs on the Ruby of .ruby-version (ADR-0040).
# ============================================================
require 'etc'
require 'json'
require 'open3'
require_relative 'run-blocks'

SHELLCHECK = ARGV[0].to_s
ROOT = File.expand_path(ARGV[1] || '.')
FLAGS = %w[--norc --external-sources --source-path=SCRIPTDIR --severity=style --format=json1].freeze

$errors = 0

def fail!(file, msg, line: nil, col: nil)
  puts Annotation.error("#{msg} (backlog #0-149)", file: file, line: line, col: col)
  $errors += 1
end

def stop!(msg)
  puts Annotation.error("#{msg} (backlog #0-149)")
  exit 1
end

def finding(c)
  "SC#{c['code']} (#{c['level']}): #{c['message']}"
end

# shellcheck's own verdict: 0 no finding, 1 findings; any other exit status (or output that is not its
# JSON) means it did not check, and is a failure, not a pass.
def shellcheck(args, input: nil)
  out, err, status = Open3.capture3(SHELLCHECK, *FLAGS, *args, stdin_data: input.to_s, chdir: ROOT)
  unless [0, 1].include?(status.exitstatus)
    stop!("shellcheck exited #{status.exitstatus.inspect}: #{err.lines.first.to_s.strip}")
  end
  JSON.parse(out).fetch('comments')
rescue SystemCallError => e
  stop!("cannot run shellcheck #{SHELLCHECK}: #{e.message}")
rescue JSON::ParserError, KeyError, TypeError
  stop!("shellcheck printed no JSON report: #{out.to_s.lines.first.to_s.strip}")
end

stop!('usage: check-shell.rb <shellcheck> [<repository root>]') if SHELLCHECK.empty?

files, err, status = Open3.capture3('git', '-C', ROOT, 'ls-files', '-z', '--', '*.sh', 'plugins/autopilot/bin/*')
stop!("git ls-files failed in #{ROOT}: #{err.lines.first.to_s.strip}") unless status.success?
files = files.split("\0")
stop!("no tracked .sh file under #{ROOT}: run from the repository root") if files.empty?

# 1. The scripts, in batches (backlog #0-343). A batch whose shellcheck fails stops the check: stop! prints its error
# and exits in its thread, and the SystemExit, which `rescue nil` does not catch, ends the process at the first join
# that meets it (exit 1, fail closed); the batches still running end with it. Findings are sorted and made unique: a
# finding shellcheck reported in a sourced file read by two batches would otherwise come twice.
jobs = (ENV['SHELLCHECK_JOBS'] || Etc.nprocessors).to_i
stop!("SHELLCHECK_JOBS must be a positive number, not: #{ENV['SHELLCHECK_JOBS']}") unless jobs.positive?
Thread.report_on_exception = false
batches = files.each_slice((files.size / jobs.to_f).ceil).to_a
threads = batches.map { |batch| Thread.new { shellcheck(['--', *batch]) } }
threads.each { |t| t.join rescue nil }
threads.map(&:value).flatten(1).sort_by { |c| [c['file'].to_s, c['line'].to_i, c['column'].to_i, c['code'].to_i] }.uniq.each do |c|
  fail!(c['file'], finding(c), line: c['line'], col: c['column'])
end

# 2. The composite actions' steps.
blocks, unreadable = RunBlocks.of(ROOT, RunBlocks.actions(ROOT))
unreadable.each { |file, msg| fail!(file, msg) }
checked = 0
skipped = 0
blocks.each do |b|
  if b.shell.to_s.strip.empty?
    fail!(b.file, "step '#{b.step}' has no shell: a composite action's run step must name one", line: b.line)
    next
  end
  shell = File.basename(b.shell.split.first)
  unless %w[bash sh].include?(shell)
    skipped += 1
    next
  end
  checked += 1
  text = b.text.gsub(/\$\{\{.*?\}\}/) { |m| '_' * m.length }
  shellcheck(["--shell=#{shell}", '-'], input: text).each do |c|
    # A folded block's lines are joined, so only its first line maps back to the file.
    line = b.folded ? b.line : b.line + c['line'] - 1
    col = b.column && c['column'] + b.column
    fail!(b.file, "step '#{b.step}': #{finding(c)}", line: line, col: col)
  end
end

exit 1 if $errors > 0
note = skipped > 0 ? " (#{skipped} in another shell not checked)" : ''
puts "shellcheck: #{files.size} script(s) and #{checked} composite action step(s)#{note}, no finding."
