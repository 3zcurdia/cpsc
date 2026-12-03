# frozen_string_literal: true

require_relative "lib/cpsc/version"

Gem::Specification.new do |spec|
  spec.name = "cpsc"
  spec.version = CPSC::VERSION
  spec.authors = ["Luis Ezcurdia Razo"]
  spec.email = ["ing.ezcurdia@gmail.com"]
  spec.license = "MIT"

  spec.summary = "U.S. Consumer Product Safety Commission (CPSC) recalls API wrapper"
  spec.description = "A dependency-free Ruby client for the U.S. Consumer Product Safety Commission " \
                     "recalls REST API (saferproducts.gov)."
  spec.homepage = "https://github.com/3zcurdia/cpsc"
  spec.required_ruby_version = ">= 3.3"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      f.match(%r{\A(?:(?:bin|test|spec|features)/|\.(?:git|github|rubocop)|Gemfile|Rakefile|mise\.toml|AGENTS\.md)})
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
end
