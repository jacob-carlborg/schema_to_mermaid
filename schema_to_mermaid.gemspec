# frozen_string_literal: true

require_relative "lib/schema_to_mermaid/version"

Gem::Specification.new do |spec|
  spec.name = "schema_to_mermaid"
  spec.version = SchemaToMermaid::VERSION
  spec.authors = ["ApoEx"]
  spec.email = ["dev@apoex.se"]

  spec.summary = "Convert Rails db/schema.rb to Mermaid ER diagrams"
  spec.description = "Parses ActiveRecord Ruby schema files (schema.rb) and outputs Mermaid ER diagrams, optionally wrapped in Markdown."
  spec.homepage = ""
  spec.license = "Proprietary"

  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir.chdir(__dir__) do
    Dir[
      "README.md",
      "exe/*",
      "lib/**/*.rb",
    ]
  end

  spec.bindir = "exe"
  spec.executables = ["schema-to-mermaid"]
  spec.require_paths = ["lib"]

  spec.metadata["rubygems_mfa_required"] = "true"
end
