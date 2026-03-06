# frozen_string_literal: true

require_relative 'lib/docx_replace/version'

Gem::Specification.new do |spec|
  spec.name = 'docx_replace'
  spec.version = DocxReplace::VERSION
  spec.authors = ['Adam Albrecht']
  spec.email = ['adam.albrecht@gmail.com']

  spec.summary = 'Find and replace variables inside a Microsoft Word (.docx) template'
  spec.description = 'Find and replace variables inside a Microsoft Word (.docx) template'
  spec.homepage = 'https://github.com/adamalbrecht/docx_replace'
  spec.license = 'MIT'
  spec.required_ruby_version = '3.3.0'

  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0")
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}).map { |file| File.basename(file) }
  spec.require_paths = ['lib']

  spec.add_dependency 'rubyzip', '>= 1.2.1', '< 3.0'
  spec.add_dependency 'zeitwerk', '~> 2.6'
end
