# frozen_string_literal: true

module SchemaToMermaid
  class Parser
    CREATE_TABLE_RE = /\A\s*create_table\s+"(?<table>[^"]+)"(?<opts>.*)\s+do\s+\|t\|\s*\z/
    ADD_FOREIGN_KEY_RE = /\A\s*add_foreign_key\s+"(?<from>[^"]+)",\s*"(?<to>[^"]+)"(?<opts>.*)\z/

    COLUMN_RE = /\A\s*t\.(?<type>[a-z_]+)\s+"(?<name>[^"]+)"(?:,\s*(?<rest>.*))?\z/
    GENERIC_COLUMN_RE = /\A\s*t\.column\s+"(?<name>[^"]+)",\s*(?<type>:[a-z_]+|"[a-z_]+")(?<rest>.*)\z/

    def self.parse(schema_rb)
      new.parse(schema_rb)
    end

    def parse(schema_rb)
      schema = Schema.new

      current_table = nil
      in_table_block = false

      schema_rb.each_line(chomp: true) do |line|
        if !in_table_block
          if (m = line.match(CREATE_TABLE_RE))
            table_name = m[:table]
            opts = m[:opts].to_s

            has_id = !opts.match?(/\bid:\s*false\b/)
            id_type = extract_id_type(opts)

            current_table = Table.new(name: table_name, has_id: has_id, id_type: id_type)
            schema.tables[table_name] = current_table
            in_table_block = true
            next
          end

          if (m = line.match(ADD_FOREIGN_KEY_RE))
            from_table = m[:from]
            to_table = m[:to]
            column = extract_fk_column(m[:opts].to_s)
            schema.foreign_keys << ForeignKey.new(from_table: from_table, to_table: to_table, column: column)
            next
          end

          next
        end

        # inside a create_table block
        if line.match?(/\A\s*end\s*\z/)
          current_table = nil
          in_table_block = false
          next
        end

        next unless current_table

        if (m = line.match(COLUMN_RE))
          type = m[:type]
          name = m[:name]
          # These DSL calls are not columns and should not be emitted as attributes.
          next if type == "index" || type == "check_constraint"
          current_table.columns << Column.new(name: name, type: normalize_type(type), flags: [])
          next
        end

        if (m = line.match(GENERIC_COLUMN_RE))
          name = m[:name]
          raw_type = m[:type]
          type = raw_type.start_with?(":") ? raw_type.delete_prefix(":") : raw_type.delete_prefix('"').delete_suffix('"')
          current_table.columns << Column.new(name: name, type: normalize_type(type), flags: [])
          next
        end
      end

      schema
    end

    private

    def extract_id_type(opts)
      return nil unless (m = opts.match(/\bid:\s*:(?<id_type>[a-z_]+)\b/))
      m[:id_type]
    end

    def extract_fk_column(opts)
      return nil unless (m = opts.match(/\bcolumn:\s*"(?<col>[^"]+)"/))
      m[:col]
    end

    def normalize_type(type)
      case type
      when "bigint" then "bigint"
      when "integer" then "integer"
      when "decimal" then "decimal"
      when "float" then "float"
      when "string" then "string"
      when "text" then "text"
      when "datetime" then "datetime"
      when "date" then "date"
      when "boolean" then "boolean"
      when "json" then "json"
      when "jsonb" then "jsonb"
      when "uuid" then "uuid"
      else
        type
      end
    end
  end
end
