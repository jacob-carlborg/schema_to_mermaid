# frozen_string_literal: true

module SchemaToMermaid
  Column = Struct.new(:name, :type, :flags, keyword_init: true) do
    def initialize(name:, type:, flags: [])
      super
    end
  end

  Table = Struct.new(:name, :columns, :has_id, :id_type, keyword_init: true) do
    def initialize(name:, columns: [], has_id: true, id_type: nil)
      super
    end
  end

  ForeignKey = Struct.new(:from_table, :to_table, :column, keyword_init: true)

  Schema = Struct.new(:tables, :foreign_keys, keyword_init: true) do
    def initialize(tables: {}, foreign_keys: [])
      super
    end

    def table_names
      tables.keys
    end
  end
end
