require 'simplecov'
require 'undercover/simplecov_formatter'

SimpleCov.formatter = SimpleCov::Formatter::Undercover

SimpleCov.start do
  add_filter(/^\/spec\//)
  enable_coverage(:branch)
end
