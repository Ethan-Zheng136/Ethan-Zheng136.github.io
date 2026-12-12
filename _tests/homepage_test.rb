require "jekyll"
require "kramdown"
require "minitest/autorun"
require "nokogiri"
require "tmpdir"

class HomepageTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  NEOLIX = "https://www.neolix.ai/en"
  GREETING = "Hi there 👋 Welcome to my Homepage!"

  def test_welcome_heading_pauses_at_the_wave
    source = File.read(File.join(ROOT, "_includes/welcome-heading.html"))
    site = Struct.new(:config).new({ "baseurl" => "/preview" })
    markup = Liquid::Template.parse(source).render!({}, registers: { site: site })
    heading = Nokogiri::HTML.fragment(markup).at_css("h1")
    letters = heading.css(".greeting-letter")

    assert_equal GREETING, heading["aria-label"]
    assert_equal GREETING.delete(" ").chars, letters.map { |letter| letter.at_css("img") ? "👋" : letter.text }
    assert_equal "/preview/images/Hi.gif", heading.at_css("img")["src"]
    delays = letters.map { |letter| Integer(letter["style"].match(/--delay:(\d+)ms/)[1]) }
    assert_equal 0, delays.first
    assert_equal 4500, delays.last
    delays.each_cons(2).with_index do |(before, after), index|
      assert_equal(letters[index].at_css("img") ? 1250 : 125, after - before)
    end
  end

  def test_intro_markdown_links_to_neolix
    intro = File.readlines(File.join(ROOT, "_pages/about.md")).find { |line| line.start_with?("Previously I worked at") }
    links = Nokogiri::HTML.fragment(Kramdown::Document.new(intro).to_html).css("a")
    assert_equal NEOLIX, links.find { |link| link.text == "Neolix" }["href"]
    assert_equal "", links.find { |link| link.text == "LightWheel" }["href"]
  end

  def test_built_homepage_greeting_and_links
    Dir.mktmpdir do |destination|
      assert system({ "JEKYLL_ENV" => "production" }, "bundle", "exec", "jekyll", "build",
                    "--destination", destination, chdir: ROOT)
      page = Nokogiri::HTML(File.read(File.join(destination, "index.html")))
      heading = page.at_css("h1.main-heading")
      heading.at_css("img").replace("👋")
      assert_equal GREETING, heading.text.strip
      assert_equal GREETING.split, heading.css('.greeting-word[aria-hidden="true"]').map(&:text)
      assert_equal %w[Neolix Neolix-AD], page.css("a[href='#{NEOLIX}']").map(&:text)
      assert_equal "", page.xpath("//li//a[text()='Neolix']").first["href"]
      hyper = page.css(".publication-card").find { |card| card.at_css('img[alt="Hyper"]') }
      links = hyper.css("a").to_h { |link| [link.text, link["href"]] }
      assert_equal "https://github.com/Ethan-Zheng136/Hyper-2", links["[code]"]
      assert_equal "https://arxiv.org/abs/2608.22238", links["[arxiv]"]
    end
  end
end
