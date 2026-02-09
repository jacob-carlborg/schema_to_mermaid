# frozen_string_literal: true

module SchemaToMermaid
  class Mermaid
    def self.generate(schema, include_columns: true)
      new(schema, include_columns: include_columns).generate
    end

    def initialize(schema, include_columns:)
      @schema = schema
      @include_columns = include_columns
    end

    def generate
      table_names = @schema.table_names.sort
      inferred_fks = infer_foreign_keys
      explicit_fks = @schema.foreign_keys

      fk_edges = (explicit_fks + inferred_fks).uniq { |fk| [fk.from_table, fk.to_table, fk.column] }
      fk_edges.select! { |fk| @schema.tables.key?(fk.from_table) && @schema.tables.key?(fk.to_table) }

      out = +"erDiagram\n"

      table_names.each do |name|
        table = @schema.tables.fetch(name)
        out << "  #{name} {\n"
        if @include_columns
          out << "    #{default_id_type(table)} id PK\n" if table.has_id

          table.columns.sort_by(&:name).each do |col|
            flags = foreign_key_flags_for(name, col.name, fk_edges)
            flags_str = flags.empty? ? "" : " #{flags.join(" ")}"
            out << "    #{col.type} #{col.name}#{flags_str}\n"
          end
        end
        out << "  }\n"
      end

      fk_edges.sort_by { |fk| [fk.to_table, fk.from_table, fk.column || ""] }.each do |fk|
        label = fk.column || "fk"
        out << "  #{fk.to_table} ||--o{ #{fk.from_table} : \"#{escape_mermaid(label)}\"\n"
      end

      out
    end

    private

    def escape_mermaid(str)
      str.to_s.gsub("\\\"", "'")
    end

    def default_id_type(table)
      case table.id_type
      when "serial" then "integer"
      when "uuid" then "uuid"
      when nil then "bigint"
      else
        table.id_type
      end
    end

    def foreign_key_flags_for(table_name, column_name, fks)
      return [] unless column_name.end_with?("_id")
      (fks.any? { |fk| fk.from_table == table_name && fk.column == column_name }) ? ["FK"] : []
    end

    def infer_foreign_keys
      fks = []
      table_names = @schema.table_names
      table_set = @schema.tables

      table_set.each_value do |table|
        table.columns.each do |col|
          next unless col.name.end_with?("_id")

          base = col.name.delete_suffix("_id")
          to_table = guess_table_name(base, table_names)
          next unless to_table

          fks << ForeignKey.new(from_table: table.name, to_table: to_table, column: col.name)
        end
      end

      fks
    end

    def guess_table_name(base, table_names)
      candidates = []

      candidates << "#{base}s"
      candidates << "#{base}es"
      candidates << "#{base[0..-2]}ies" if base.end_with?("y")
      candidates << "people" if base == "person"

      candidates.find { |t| table_names.include?(t) }
    end
  end
end
