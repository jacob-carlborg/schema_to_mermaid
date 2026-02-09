# frozen_string_literal: true

require "optparse"

module SchemaToMermaid
  class CLI
    def self.run(argv)
      new(argv).run
    end

    def initialize(argv)
      @argv = argv.dup
    end

    def run
      options = {
        input: "db/schema.rb",
        output: nil,
        include_columns: true,
        format: nil,
      }

      parser = OptionParser.new do |opts|
        opts.banner = "Usage: schema-to-mermaid [options] [schema.rb]"

        opts.on("-o", "--output FILE", "Write output to FILE (default: stdout)") do |v|
          options[:output] = v
        end

        opts.on("--[no-]columns", "Include column lists (default: true)") do |v|
          options[:include_columns] = v
        end

        opts.on("--format FORMAT", "Output format: markdown|mermaid (default: markdown)") do |v|
          options[:format] = v
        end

        opts.on("--raw", "Alias for --format mermaid") do
          options[:format] = "mermaid"
        end

        opts.on("-h", "--help", "Show this help") do
          puts opts
          return 0
        end
      end

      parser.parse!(@argv)
      options[:input] = @argv.shift if @argv[0]

      schema_rb = File.read(options.fetch(:input))
      schema = Parser.parse(schema_rb)

      format = options[:format]
      if format.nil? && options[:output]
        ext = File.extname(options[:output].to_s).downcase
        format = "mermaid" if ext == ".mmd" || ext == ".mermaid"
      end
      format ||= "markdown"

      output = case format
      when "markdown" then MermaidMarkdown.generate(schema, include_columns: options.fetch(:include_columns))
      when "mermaid" then Mermaid.generate(schema, include_columns: options.fetch(:include_columns))
      else
        warn("Unknown --format #{format.inspect} (expected: markdown|mermaid)")
        return 2
      end

      if options[:output]
        File.write(options.fetch(:output), output)
      else
        $stdout.write(output)
      end

      0
    end
  end
end
