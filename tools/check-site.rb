# frozen_string_literal: true

require "jekyll"
require "nokogiri"
require "uri"
require "yaml"

CATEGORIES = ["Featured", "Translation Control", "Computational", "Collaborative Publications"].freeze

# Existing content issues. Warn only for these exact cases until the posts and
# citations are corrected. A new broken reference or a third paper still fails.
KNOWN_MISSING_IMAGES = %w[
  /posts/amber_regeneron/img/team/amber_luo.jpg
  /posts/bioinformatics_publication/img/publications/2020_bioinfomatics.jpg
  /posts/bioinformatics_publication/img/publications/ribo_file.jpg
  /posts/nsp1-on-rna-cover/img/publications/nsp1_paper_on_the_cover_of_rna.gif
  /posts/nsp1-rna-award/img/publications/nsp1_paper_on_the_cover_of_rna.gif
  /posts/ribo-ecosystem/img/publications/2020_bioinfomatics.jpg
].freeze
KNOWN_DUPLICATE = {
  "10.1038/s41587-025-02718-5" => %w[2026-01-Buffer.md 2026-08-TEC.md]
}.freeze

def check_publications(pages, errors)
  sections = CATEGORIES.to_h { |name| [name, []] }
  dois = Hash.new { |hash, key| hash[key] = [] }

  Dir.glob("_publications/*.md").reverse_each do |file|
    paper = YAML.safe_load_file(file)
    unless paper.is_a?(Hash)
      errors << "#{file} is missing publication metadata"
      next
    end
    %w[title authors journal doi link].each do |field|
      value = paper[field]
      errors << "#{file} needs a nonempty #{field}" unless value.is_a?(String) && !value.strip.empty?
    end
    errors << "#{file} needs a four-digit year" unless paper["year"].to_s.match?(/\A\d{4}\z/)
    errors << "#{file} needs an HTTP(S) link" unless paper["link"].to_s.match?(%r{\Ahttps?://[^/\s]+\S*\z})

    doi = paper["doi"].to_s.strip.downcase.sub(%r{\Ahttps?://(?:dx\.)?doi\.org/}, "")
    errors << "#{file} has an invalid DOI" unless doi.match?(%r{\A10\.\d{4,9}/\S+\z})
    dois[doi] << File.basename(file)

    categories = paper["categories"]
    unless categories.is_a?(Array) && categories.size == 1 && sections.key?(categories.first)
      errors << "#{file} must have exactly one category from #{CATEGORIES.join(', ')}"
      next
    end
    title = Nokogiri::HTML5.fragment(paper["title"].to_s).text.split.join(" ")
    sections[categories.first] << [title, paper["link"]]
  end

  dois.each do |doi, files|
    next if files.size == 1

    message = "Duplicate DOI #{doi} in #{files.join(', ')}"
    if KNOWN_DUPLICATE[doi] == files.sort
      warn "Known issue: #{message}"
    else
      errors << message
    end
  end

  # Compare the rendered list with the source, including grouping, numbering
  # and links. Checking the count alone could hide a duplicate and an omission.
  number = 0
  expected = []
  sections.each do |category, papers|
    expected << category
    papers.each do |title, link|
      number += 1
      expected << ["#{number}. #{title}", link]
    end
  end
  errors << "No publications found" if number.zero?
  %w[publications selected_publications].each do |tab|
    page = pages["/#{tab}/index.html"]
    actual = page&.css("#post-list > h2, #post-list > a.card-wrapper")&.map do |node|
      next node.text.strip if node.name == "h2"

      [node.at_css(".card-title")&.text.to_s.split.join(" "), node["href"]]
    end
    next if actual == expected

    index = (0...expected.size).find { |i| expected[i] != actual&.at(i) } || expected.size
    errors << "/#{tab}/ expected #{expected[index].inspect}, found #{actual&.at(index).inspect}"
  end
end

def check_links(pages, root, config, errors)
  origin = URI(config.fetch("url"))
  prefix = config["baseurl"].to_s.delete_suffix("/")
  pages.each do |path, page|
    base = origin + "#{prefix}#{path}"
    page.xpath("//@href | //@src | //@data-src").map(&:value).uniq.each do |reference|
      next if reference.match?(/\A(?:data|mailto|tel|javascript):/i) || reference == "#"

      uri = base + reference
      next unless uri.host == origin.host

      target = URI::DEFAULT_PARSER.unescape(uri.path)
      target = target.delete_prefix(prefix) if target.start_with?("#{prefix}/")
      target += "index.html" if target.end_with?("/")
      target += "/index.html" if File.directory?(File.join(root, target))
      # GitHub Pages also serves HTML files at extensionless URLs.
      target += ".html" if File.extname(target).empty? && pages.key?("#{target}.html")
      unless File.file?(File.join(root, target))
        message = "#{path} points to missing file #{target}"
        if KNOWN_MISSING_IMAGES.include?(target) && target == "#{File.dirname(path)}/#{reference}"
          warn "Known issue: #{message}"
        else
          errors << message
        end
        next
      end

      fragment = URI::DEFAULT_PARSER.unescape(uri.fragment.to_s)
      next if fragment.empty? || !pages.key?(target)

      unless pages[target].at_xpath("//*[@id=$id or @name=$id]", nil, { "id" => fragment })
        errors << "#{path} points to missing anchor #{reference}"
      end
    rescue URI::Error
      errors << "#{path} contains invalid URL #{reference.inspect}"
    end
  end
end

root, configs = ARGV
config = Jekyll.configuration("config" => configs.split(","))
pages = Dir.glob("**/*.html", base: root).to_h do |path|
  ["/#{path}", Nokogiri::HTML5(File.read(File.join(root, path)))]
end
errors = []
check_publications(pages, errors)
check_links(pages, root, config, errors)
abort errors.join("\n") unless errors.empty?

puts "Checked publication metadata, both publication lists and local links across #{pages.size} HTML files."
