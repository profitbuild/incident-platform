# ============================================================
# Every test script runs in CI (backlog #0-340, ADR-0069). The workflows run the test scripts by name, as steps of
# their own or as the list of one step (Factory guards' parallel step, #0-339), and nothing compared those names with
# the scripts that exist: a new test script nobody wires in, or one dropped from a list while a step is edited, passed
# every check untested, its green local run saying nothing about CI (the architecture review's ruleGap of #0-339).
#
# A test script is `.github/scripts/test-*.{sh,rb,mjs}`. The autopilot plugin's (plugins/autopilot/hooks/test-hooks.sh,
# tests/ and checks/) are not read here since backlog #0-393: profitbuild/factory's CI runs them on every change of the plugin, and
# .factory/plugin.pin names a commit of its main. Each must be run by a `run:`
# block of a workflow or a composite action, as RunBlocks.runs_script? reads "run" (the rule check-rule-claims.rb
# applies to an "Enforced by" script: named outside a comment, not echoed, not `|| true`), or be named in
# `.github/scripts/test-scripts-exempt.txt` with its reason (a test another script runs, choosing its cases): the
# reason says `run by <script>`, and that script exists, runs it (read as a run block is, review round 1) and is run by
# a step itself (review round 2).
# It fails on:
#   - a test script no block runs and no exemption names (named);
#   - a test script with the file name of one of the plugin's (a step names one by its name, and two steps here run a
#     plugin's test: an old copy brought back here would pass for it, unrun; the independent review of #0-393);
#   - an exemption without a reason, of a script that does not exist, of one a block runs anyway (stale), or whose
#     reason names no `run by <script>` that exists and runs it;
#   - a block that names a test script that does not exist, the plugin's included (a renamed or deleted script left in a
#     step);
#   - a workflow or action it cannot read, or an exemption file it cannot read (fail closed).
# Any workflow counts, not only the required ones: whether a job runs on pull requests is check-rule-claims.rb's
# question for the scripts a rule leans on; this one asks only that nothing is left out.
#
# Run from the repository root (CI: factory-guards, after its own cases in test-check-test-scripts.sh), or with the
# root as the only argument. Runs on the Ruby of .ruby-version (ADR-0040).
# ============================================================
require_relative 'run-blocks'

ROOT = File.expand_path(ARGV[0] || '.')
EXEMPT = '.github/scripts/test-scripts-exempt.txt'
PATTERNS = ['.github/scripts/test-*.sh', '.github/scripts/test-*.rb', '.github/scripts/test-*.mjs'].freeze
# A test script's path as a step names it (`./` or `$GITHUB_WORKSPACE/` in front of it changes nothing).
NAMED = %r{(?<![\w.-])(\.github/scripts/test-[\w.-]+\.(?:sh|rb|mjs)|plugins/autopilot/(?:hooks|tests|checks)/test-[\w.-]+\.(?:sh|mjs))(?![\w.-])}.freeze

failures = 0
fail_with = lambda do |msg, file = nil|
  puts Annotation.error(msg, file: file)
  failures += 1
end

scripts = PATTERNS.flat_map { |p| Dir.glob(File.join(ROOT, p)) }.map { |f| f.sub("#{ROOT}/", '') }.sort.uniq
fail_with.call("no test script found under #{ROOT}: the patterns or the root are wrong") if scripts.empty?
plugin_tests = Dir.glob(File.join(ROOT, 'plugins/autopilot/{hooks,tests,checks}/test-*')).map { |f| f.sub("#{ROOT}/", '') }
(scripts + plugin_tests).sort.group_by { |s| File.basename(s) }.each do |base, paths|
  next if paths.size < 2
  fail_with.call("#{paths.join(' and ')} share the name #{base}: a step names a test script by its file name, so " \
                 'two of one name could pass for each other; rename one', paths.first)
end
# Where an exemption's runner may live: the script directories CI and the factory run from.
RUNNER_DIRS = ['.github/scripts', 'scripts/*'].freeze

blocks, errors = RunBlocks.of(ROOT, RunBlocks.workflows(ROOT) + RunBlocks.actions(ROOT))
errors.each { |file, msg| fail_with.call(msg, file) }
fail_with.call('no run: block found in .github/workflows or .github/actions') if blocks.empty? && errors.empty?

exempt = {}
exempt_path = File.join(ROOT, EXEMPT)
if File.file?(exempt_path)
  File.readlines(exempt_path, chomp: true).each_with_index do |line, i|
    next if line.strip.empty? || line.lstrip.start_with?('#')
    name, reason = line.strip.split(/\s+/, 2)
    where = "#{EXEMPT}:#{i + 1}"
    if reason.nil? || reason.strip.empty?
      fail_with.call("#{where}: the exemption of #{name} gives no reason", EXEMPT)
    elsif scripts.none? { |s| File.basename(s) == name }
      fail_with.call("#{where}: #{name} is exempted but no such test script exists", EXEMPT)
    elsif (runner = reason[/\brun by ([\w.-]+\.(?:sh|rb|mjs))\b/, 1]).nil?
      fail_with.call("#{where}: the reason for #{name} names no `run by <script>`", EXEMPT)
    else
      path = RUNNER_DIRS.flat_map { |d| Dir.glob(File.join(ROOT, d, runner)) }.first
      if path.nil?
        fail_with.call("#{where}: #{name} is said to be run by #{runner}, which does not exist", EXEMPT)
      elsif !RunBlocks.runs_script?(File.read(path), name)
        fail_with.call("#{where}: #{runner} does not run #{name} (only a comment or nothing names it)", EXEMPT)
      elsif blocks.none? { |b| RunBlocks.runs_script?(b.text, runner) }
        # Review round 2: a runner no step runs leaves the exempted script unrun as well.
        fail_with.call("#{where}: #{name} is run by #{runner}, but no step of a workflow or composite action runs " \
                       "#{runner}", EXEMPT)
      else
        exempt[name] = reason
      end
    end
  end
else
  fail_with.call("#{EXEMPT} cannot be read", EXEMPT)
end

scripts.each do |path|
  base = File.basename(path)
  run_by = blocks.select { |b| RunBlocks.runs_script?(b.text, base) }
  if exempt.key?(base)
    unless run_by.empty?
      b = run_by.first
      fail_with.call("#{base} is exempted in #{EXEMPT} but #{b.file} (#{b.step}) runs it: drop the exemption", EXEMPT)
    end
  elsif run_by.empty?
    fail_with.call("#{path} is run by no step of a workflow or composite action: run it in one (Factory guards " \
                   "for a factory script), or exempt it with its reason in #{EXEMPT}", path)
  end
end

blocks.each do |b|
  b.text.each_line do |l|
    line = l.sub(/(?:\A|\s)#.*/, '')
    line.scan(NAMED).flatten.each do |named|
      next if scripts.include?(named) || (named.start_with?('plugins/') && File.file?(File.join(ROOT, named)))
      fail_with.call("#{b.file} (#{b.step}) names #{named}, which does not exist", b.file)
    end
  end
end

if failures.positive?
  puts "#{failures} test script finding(s)."
  exit 1
end
puts "All #{scripts.size} test scripts run in CI (#{exempt.size} exempted, each with its reason)."
