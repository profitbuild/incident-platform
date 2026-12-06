# ============================================================
# The autopilot plugin's text names no product (backlog #0-348, step 4c.1 of .ai/context/migration/plugin.md).
#
# The plugin (plugins/autopilot/, ADR-0070) is built here before it moves to profitbuild/factory and runs other
# products (step 6, #0-350). Its agents, skills and workflows told every product about this one: its modules
# (`incident-service`), its stack (`./mvnw`, Flyway, JaCoCo) and its domain (tenants, Kafka). What they named now lives
# where the product keeps it: the domain and the stack in the product's CLAUDE.md "Commands" (read as `factory`'s
# plugin reads it, #0-299), the base branch and the labels in .factory/autopilot.json, passed to the shipper by the
# workflow. This refuses, in plugins/autopilot/{agents,skills,workflows,rules}/ (rules/ since step 4c.2, the core
# rules moved there), a line that names
#   - a module of the product: every `modules` entry of .factory/autopilot.json (a name without a hyphen, `shared`,
#     only as a path, `shared/`, or in backticks, since it is also an English word);
#   - the stack of the configured profile (STACK below, keyed by `profile`; any case);
#   - the product's domain (DOMAIN below).
# Allowed (the owner's decisions D3 and D4 of #0-348):
#   - the stack's names inside an agent's command list: the one `<!-- commands:start -->` … `<!-- commands:end -->` of an
#     agent's definition (agents/*.md), the list check-agent-commands.rb holds against the hooks and the allow rules,
#     whose forms need a real command (#0-207), with made-up modules (`orders-service`); a module or a domain name there
#     is still refused. A second list in an agent, a list that is never closed, or one in a skill or a workflow (which
#     check-agent-commands.rb does not read) is refused itself (an independent review of #0-348);
#   - the hosts the product's configuration lets the verifier fetch (`verifierDomains`: `repo1.maven.org/maven2/`, …),
#     taken out of a line with the rest of their URL before it is read.
# History is not exempt: `backlog #…`, `ADR-…` and `.ai/` paths stay because they are none of these names, but a
# sentence of history that names a module or the stack is refused like any other (D3 keeps the references, not the
# names).
# Not looked at: the plugin's hooks, scripts and profiles (code; a profile is the stack's on purpose): #0-372.
#
# Run from the repository root (CI: Factory guards, after its cases in test-check-plugin-neutral.sh), or with the root
# as the only argument. Runs on the Ruby of .ruby-version (ADR-0040).
# ============================================================
require 'json'
require_relative 'run-blocks'

ROOT = File.expand_path(ARGV[0] || '.')
DIRS = %w[agents skills workflows rules].freeze
START = '<!-- commands:start -->'
STOP = '<!-- commands:end -->'

# The stack of each profile the plugin has: the words a product of that stack writes and another stack would not
# read. Matched in any case (`maven` as `Maven`); the verifier's hosts are taken out first (above).
STACK = {
  # Matched inside a word too (`-Dmaven.test.skip`, `MAVEN_OPTS`, `springframework`; the independent review of 4c.2), the
  # whole word reported.
  'spring-boot' => [/\.\/mvnw\b/i, /\bmvnw\b/i, /\bmvn\b/i, /\w*maven\w*/i, /\bflyway\b/i, /\w*spring\w*/i, /\bjacoco\b/i,
                    /\bsurefire\b/i, /\bpom\.xml\b/i, /\bpoms?\b/i, /\btestcontainers\b/i, /\bjava\b/i, /\.java\b/i,
                    /\bgradlew?\b/i, /\bdependency:tree\b/i, /\bddl-auto\b/i, /\bhibernate\b/i, /\bjpa\b/i,
                    /@(?:Entity|Version|Table|Column)\b/, /\bjunit\b/i, /\bmockito\b/i, /\btomcat\b/i, /\barchunit\b/i,
                    /(?<![\w-])-pl\s/, /(?<![\w-])-D[A-Za-z](?:[\w.]*\w)?/, /\bdb\/migration\b/,
                    /\bV\d+__\w*/, /\bapplication(?:-\w+)?\.ya?ml\b/]
}.freeze
# This product's domain: what its code and rules are about, which another product's agents must not be told. Not
# `alert`: an English word the plugin may use for its own sense ("alert the owner").
DOMAIN = [/\w*tenan(?:t|cy)\w*/i, /[\w-]*incident[\w-]*/i, /\bkafka\b/i, /\bshedlock\b/i, /\bgemini\b/i,
          /\bescalations?\b/i, /\bpostmortems?\b/i, /\bon-?call\b/i, /\bslack\b/i,
          /\balerts\.(?:raw|resolved|dead-letter)\b/i, /\baudit\.events\b/i].freeze

$errors = 0
def fail!(file, line, msg)
  puts Annotation.error("#{msg} (backlog #0-348)", file: file, line: line)
  $errors += 1
end

config_file = File.join(ROOT, '.factory', 'autopilot.json')
begin
  config = JSON.parse(File.read(config_file))
rescue StandardError => e
  puts Annotation.error("cannot read #{config_file}: #{e.message} (backlog #0-348)")
  exit 1
end
modules = Array(config['modules']).map(&:to_s).reject(&:empty?)
stack = STACK[config['profile'].to_s]
if modules.empty?
  puts Annotation.error("#{config_file} names no modules: nothing to hold the plugin's text against (backlog #0-348)")
  exit 1
end
if stack.nil?
  puts Annotation.error("no stack for #{config['profile'].inspect}, the profile #{config_file} names: add its words to " \
                        'STACK (backlog #0-348)')
  exit 1
end
# A module with a hyphen is a name nobody writes by chance; one without (`shared`) is also a word, so only its path or
# its name in backticks counts.
MODULE_RES = modules.map do |m|
  q = Regexp.escape(m)
  m.include?('-') ? /(?<![\w-])#{q}(?![\w-])/ : /(?<![\w-])#{q}\/|`#{q}`/
end.freeze
# A verifier host with the rest of its URL, up to a space, a backtick, a quote or a closing bracket.
HOSTS = Array(config['verifierDomains']).map(&:to_s).reject(&:empty?)
                                        .map { |d| /(https?:\/\/)?#{Regexp.escape(d)}[^\s`'")\]]*/ }.freeze

files = DIRS.flat_map { |d| Dir.glob(File.join(ROOT, 'plugins', 'autopilot', d, '**', '*')) }.select { |f| File.file?(f) }.sort
if files.empty?
  puts Annotation.error("no file under #{ROOT}/plugins/autopilot/{#{DIRS.join(',')}}: run from the repository root (backlog #0-348)")
  exit 1
end

files.each do |path|
  rel = path.delete_prefix("#{ROOT}/")
  agent = rel.match?(%r{\Aplugins/autopilot/agents/[^/]+\.md\z})
  in_commands = false
  lists = 0
  open_line = nil
  File.readlines(path, chomp: true).each_with_index do |raw, i|
    line = i + 1
    text = raw.dup
    if text.include?(START)
      if !agent
        fail!(rel, line, 'holds a command list: only an agent\'s definition has one (check-agent-commands.rb reads ' \
                         'agents/*.md), so here it would only hide the stack from this check')
      elsif lists.positive?
        fail!(rel, line, 'holds a second command list: check-agent-commands.rb reads only the first')
      else
        in_commands = true
        open_line = line
      end
      lists += 1
      text = text.sub(START, '')
    end
    # The line that closes the list is read as outside it: what follows the marker is prose again.
    if text.include?(STOP)
      text = text.sub(STOP, '')
      in_commands = false
      open_line = nil
    end
    HOSTS.each { |re| text = text.gsub(re, '') }
    MODULE_RES.each do |re|
      found = text[re] or next
      fail!(rel, line, "names the product's module #{found.inspect}: the plugin's text names none; an example uses a " \
                       'made-up one (`orders-service`), what the product says goes to its CLAUDE.md')
    end
    # One finding per line for the domain: `incident-platform` is also `incident`.
    found = DOMAIN.map { |re| text[re] }.compact.max_by(&:length)
    if found
      fail!(rel, line, "names the product's domain (#{found.inspect}): say it in general terms; the product's rules " \
                       '(.ai/rules/review/<dimension>.md) and CLAUDE.md hold its own words')
    end
    unless in_commands
      stack.each do |re|
        found = text[re] or next
        fail!(rel, line, "names the stack (#{found.inspect}) outside a command list: the product's CLAUDE.md " \
                         '"Commands" says how to build and test; only an agent\'s command list may hold its forms')
      end
    end
  end
  fail!(rel, open_line, "opens a command list (#{START}) it never closes (#{STOP})") if in_commands
end

if $errors.zero?
  puts "the plugin's agents, skills, workflows and core rules name no module, stack or domain of this product (#{files.size} files)"
else
  exit 1
end
