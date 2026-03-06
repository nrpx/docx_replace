# frozen_string_literal: true

require 'spec_helper'
require 'docx_replace'
require 'fileutils'
require 'tmpdir'
require 'zip'

describe DocxReplace::Doc do
  let(:output_file) { Tempfile.new('docx_replace_tmp_output') }
  let(:output_text) { docx_content(output_file) }

  it 'replaces a single variable in a very basic document' do
    doc = described_class.new(get_fixture('basic.docx'))
    doc.replace('FOOBAR', 'hello world')
    doc.commit(output_file)

    expect(output_text).to match(/hello world/)
    expect(output_text).not_to match(/FOOBAR/)
  end

  it 'can replace multiple occurrences of the same variable' do
    doc = described_class.new(get_fixture('multiple.docx'))
    doc.replace('FOOBAR', 'hello world', multiple_occurrences: true)
    doc.commit(output_file)

    expect(output_text).not_to match(/FOOBAR/)
    expect(output_text.scan('hello world').size).to eq(2)
  end

  it 'does not replace multiple occurrences unless instructed to do so' do
    doc = described_class.new(get_fixture('multiple.docx'))
    doc.replace('FOOBAR', 'hello world', multiple_occurrences: false)
    doc.commit(output_file)

    expect(output_text.scan('FOOBAR').size).to eq(1)
    expect(output_text.scan('hello world').size).to eq(1)
  end

  it 'returns matches and supports unique alias' do
    doc = described_class.new(get_fixture('multiple.docx'))

    expect(doc.matches(/FOOBAR/)).to eq(%w[FOOBAR FOOBAR])
    expect(doc.unique_matches(/FOOBAR/).uniq).to eq(['FOOBAR'])
    expect(doc.uniq_matches(/FOOBAR/).uniq).to eq(['FOOBAR'])
  end

  it 'commits in place when new path is omitted' do
    Dir.mktmpdir('docx_replace') do |tmpdir|
      in_place_file = File.join(tmpdir, 'in_place.docx')
      FileUtils.cp(get_fixture('basic.docx'), in_place_file)

      doc = described_class.new(in_place_file, tmpdir)
      doc.replace('FOOBAR', 'changed in place')
      doc.commit

      expect(docx_content(in_place_file)).to include('changed in place')
    end
  end

  private

  def get_fixture(name)
    File.join(project_root, 'spec', 'fixtures', name)
  end

  def project_root
    File.expand_path(File.dirname(__FILE__, 2))
  end

  def docx_content(path)
    zip_file = Zip::File.new(path)
    zip_file.read('word/document.xml')
  end
end
