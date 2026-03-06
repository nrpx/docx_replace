# frozen_string_literal: true

require 'fileutils'
require 'tempfile'
require 'zeitwerk'
require 'zip'

module DocxReplace
  LOADER = Zeitwerk::Loader.new
  LOADER.push_dir(File.join(__dir__, 'docx_replace'), namespace: self)
  LOADER.setup

  class Doc
    DOCUMENT_FILE_PATH = 'word/document.xml'

    attr_reader :document_content

    def initialize(path, temp_dir = nil)
      @zip_file = Zip::File.new(path)
      @temp_dir = temp_dir
      read_docx_file
    end

    def replace(pattern, replacement, multiple_occurrences: false)
      replacement_text = replacement.to_s.encode(xml: :text)
      if multiple_occurrences
        @document_content.force_encoding('UTF-8').gsub!(pattern, replacement_text)
      else
        @document_content.force_encoding('UTF-8').sub!(pattern, replacement_text)
      end
    end

    def matches(pattern)
      @document_content.scan(pattern).map do |match|
        match.is_a?(Array) ? match.first : match
      end
    end

    def unique_matches(pattern)
      matches(pattern)
    end

    alias uniq_matches unique_matches

    def commit(new_path = nil)
      write_back_to_file(new_path)
    end

    private

    def read_docx_file
      @document_content = @zip_file.read(DOCUMENT_FILE_PATH)
    end

    def write_back_to_file(new_path = nil)
      output_path = new_path || @zip_file.name
      temp_file = build_temp_file

      write_zip_to_tempfile(temp_file.path)
      FileUtils.rm_f(output_path) if output_path == @zip_file.name
      FileUtils.mv(temp_file.path, output_path)
      @zip_file = Zip::File.new(output_path, true)
    ensure
      temp_file&.close!
    end

    def build_temp_file
      return Tempfile.new('docxedit-') if @temp_dir.nil?

      Tempfile.new('docxedit-', @temp_dir)
    end

    def write_zip_to_tempfile(temp_file_path)
      Zip::OutputStream.open(temp_file_path) do |zos|
        @zip_file.entries.each do |entry|
          copy_entry(zos, entry)
        end

        zos.put_next_entry(DOCUMENT_FILE_PATH)
        zos.print @document_content
      end
    end

    def copy_entry(zip_output_stream, entry)
      return if entry.name == DOCUMENT_FILE_PATH

      zip_output_stream.put_next_entry(entry.name)
      zip_output_stream.print(entry.get_input_stream.read)
    end
  end
end
