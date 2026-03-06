# Docx Replace

`docx_replace` lets you generate `.docx` files in Ruby applications by replacing
placeholders inside a Word template. The gem intentionally stays simple and
feature-light.

## Requirements

- Ruby `3.3.0`

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'docx_replace'
```

And then execute:

```sh
bundle
```

Or install it yourself as:

```sh
gem install docx_replace
```

## Usage

Inside a Rails controller, usage can look like this (in production code, prefer
wrapping this in a dedicated service class):

```ruby
def user_report
  @user = User.find(params[:user_id])

  respond_to do |format|
    format.docx do
      doc = DocxReplace::Doc.new(
        "#{Rails.root}/lib/docx_templates/my_template.docx",
        "#{Rails.root}/tmp"
      )

      doc.replace('FIRSTNAME', @user.first_name)
      doc.replace('LASTNAME', @user.last_name)
      doc.replace('USERBIO', @user.bio)

      # Replace all occurrences of a token.
      doc.replace('BIRTHDATE', @user.birth_date, multiple_occurrences: true)

      tmp_file = Tempfile.new('word_template', "#{Rails.root}/tmp")
      doc.commit(tmp_file.path)

      send_file tmp_file.path,
                filename: "user_#{@user.id}_report.docx",
                disposition: 'attachment'
    end
  end
end
```

`commit` can also be called without arguments to overwrite the original file.

Note: Word may wrap characters in XML tags, which can prevent matching. Keep
placeholder names simple and avoid special characters.

## Development

Install dependencies:

```sh
bundle install
```

Run quality checks:

```sh
bundle exec rubocop
bundle exec rspec
```

Coverage is enforced with `SimpleCov` at a minimum of `90%` line coverage.

## CI/CD Workflows

- `PR Linter`: validates PR title against Conventional Commits.
- `CI Pipeline`: runs `rubocop` and `rspec` for pushes and non-draft PRs to `master`.
- `Coverage Report`: runs after successful CI for non-draft PRs and comments
  coverage metrics on the PR.
- `Release`: runs `release-please` after successful CI on `master` pushes.
- `Publish`: publishes gem packages to GitHub Packages when a release is published.

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

## Credits

Much of this code is based on an older gem called [docxedit](https://github.com/oliamb/docxedit). This has a few more features, but is very sensitive to the formatting of the `.docx` template.
