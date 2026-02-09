# frozen_string_literal: true

require_relative "spec_helper"

require "rspec/core"
require "rspec/expectations"

RSpec.describe "SchemaToMermaid" do
  it "parses create_table blocks and renders Mermaid ER" do
    schema_rb = <<~RUBY
      ActiveRecord::Schema.define(version: 2026_01_28_160000) do
        create_table "users", force: :cascade do |t|
          t.string "email", null: false
        end

        create_table "agreements", force: :cascade do |t|
          t.bigint "user_id", null: false
          t.string "name", null: false
        end
      end
    RUBY

    schema = SchemaToMermaid::Parser.parse(schema_rb)
    md = SchemaToMermaid::MermaidMarkdown.generate(schema)

    expect(md).to include("```mermaid")
    expect(md).to include("erDiagram")
    expect(md).to include("users {")
    expect(md).to include("agreements {")
    expect(md).to include("bigint user_id FK")
    expect(md).to include("users ||--o{ agreements")
  end

  it "respects id: false" do
    schema_rb = <<~RUBY
      ActiveRecord::Schema.define(version: 1) do
        create_table "join_table", id: false, force: :cascade do |t|
          t.bigint "left_id", null: false
          t.bigint "right_id", null: false
        end
      end
    RUBY

    schema = SchemaToMermaid::Parser.parse(schema_rb)
    md = SchemaToMermaid::MermaidMarkdown.generate(schema)

    expect(md).to include("join_table {")
    expect(md).not_to include(" id PK")
  end

  it "can render raw Mermaid output" do
    schema_rb = <<~RUBY
      ActiveRecord::Schema.define(version: 1) do
        create_table "users", force: :cascade do |t|
          t.string "email", null: false
        end
      end
    RUBY

    schema = SchemaToMermaid::Parser.parse(schema_rb)
    mmd = SchemaToMermaid::Mermaid.generate(schema)

    expect(mmd).to start_with("erDiagram\n")
    expect(mmd).not_to include("```mermaid")
  end
end
