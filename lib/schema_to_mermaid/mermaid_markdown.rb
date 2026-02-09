# frozen_string_literal: true

module SchemaToMermaid
  class MermaidMarkdown
    def self.generate(schema, include_columns: true)
      new(schema, include_columns: include_columns).generate
    end

    def initialize(schema, include_columns:)
      @schema = schema
      @include_columns = include_columns
    end

    def generate
      out = +"# Database schema\n\n"
      out << "```mermaid\n"
      out << Mermaid.generate(@schema, include_columns: @include_columns)
      out << "```\n"
      out
    end
  end
end
