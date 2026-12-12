require "kramdown"
require "minitest/autorun"
require "nokogiri"
require "tmpdir"

class HomepageTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  NEOLIX = "https://www.neolix.ai/en"

  def test_intro_markdown_links_to_neolix
    intro = File.readlines(File.join(ROOT, "_pages/about.md")).find { |line| line.start_with?("Previously I worked at") }
    links = Nokogiri::HTML.fragment(Kramdown::Document.new(intro).to_html).css("a")
    assert_equal NEOLIX, links.find { |link| link.text == "Neolix" }["href"]
    assert_equal "", links.find { |link| link.text == "LightWheel" }["href"]
  end

  def test_built_homepage_links
    Dir.mktmpdir do |destination|
      assert system({ "JEKYLL_ENV" => "production" }, "bundle", "exec", "jekyll", "build",
                    "--destination", destination, chdir: ROOT)
      page = Nokogiri::HTML(File.read(File.join(destination, "index.html")))
      assert_equal %w[Neolix Neolix-AD], page.css("a[href='#{NEOLIX}']").map(&:text)
      assert_equal "", page.xpath("//li//a[text()='Neolix']").first["href"]
      hyper = page.css(".publication-card").find { |card| card.at_css('img[alt="Hyper"]') }
      links = hyper.css("a").to_h { |link| [link.text, link["href"]] }
      assert_equal "https://github.com/Ethan-Zheng136/Hyper-2", links["[code]"]
      assert_equal "https://arxiv.org/abs/2608.22238", links["[arxiv]"]
    end
  end
end
