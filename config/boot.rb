# frozen_string_literal: true

ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require 'bundler/setup' # Set up gems listed in the Gemfile.
begin
  # bootsnap is optional — don't fail boot if it's not present
  require 'bootsnap/setup'
rescue LoadError
  # ignore
end