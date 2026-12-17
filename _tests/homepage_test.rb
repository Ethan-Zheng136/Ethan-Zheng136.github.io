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
    assert_equal 5400, delays.last
    delays.each_cons(2).with_index do |(before, after), index|
      assert_equal(letters[index].at_css("img") ? 1500 : 150, after - before)
    end
  end

  def test_intro_markdown_links_to_neolix
    intro = File.readlines(File.join(ROOT, "_pages/about.md")).find { |line| line.start_with?("Previously I worked at") }
    links = Nokogiri::HTML.fragment(Kramdown::Document.new(intro).to_html).css("a")
    assert_equal NEOLIX, links.find { |link| link.text == "Neolix" }["href"]
    assert_equal "", links.find { |link| link.text == "LightWheel" }["href"]
  end

  def test_only_guantian_is_bold_in_each_author_list
    cards = Nokogiri::HTML.fragment(File.read(File.join(ROOT, "_pages/about.md"))).css(".publication-card")
    refute_empty cards
    cards.each do |card|
      authors = card.at_css(".publication-authors")
      refute_nil authors, card.at_css("strong").text
      assert_equal ["Guantian Zheng"], authors.css("strong, b").map(&:text), card.at_css("strong").text
    end
  end

  def test_built_homepage_greeting_and_links
    Dir.mktmpdir do |destination|
      assert system({ "JEKYLL_ENV" => "production" }, "bundle", "exec", "jekyll", "build",
                    "--destination", destination, chdir: ROOT)
      page = Nokogiri::HTML(File.read(File.join(destination, "index.html")))
      cards = page.css(".publication-card")
      refute_empty cards
      cards.each do |card|
        authors = card.at_css(".publication-authors")
        refute_nil authors, card.at_css("strong").text
        assert_equal ["Guantian Zheng"], authors.css("a > strong").map(&:text)
        assert_empty authors.css('a:not([href]), a[href="#"]')
        assert_match(/\A[\s,†]*\z/, authors.xpath("./text()").map(&:text).join)
      end
      driving = cards.find { |card| card.at_css("strong").text.start_with?("Composable Driving Style") }
      assert_equal ["Wilfred Ariel Mulyawan", "Chen Lv"],
                   driving.css(".publication-authors > span").map(&:text).last(2)

      heading = page.at_css("h1.main-heading")
      heading.at_css("img").replace("👋")
      assert_equal GREETING, heading.text.strip
      assert_equal GREETING.split, heading.css('.greeting-word[aria-hidden="true"]').map(&:text)
      assert_equal NEOLIX, page.xpath("//li//a[text()='Neolix']").first["href"]
      news = page.at_css("#news + ul").css("a").to_h { |link| [link.text, link["href"]] }
      assert_equal "https://bmvc2026.bmva.org/proceedings/papers/paper_00149/", news["Hyper²"]
      assert_equal "https://openaccess.thecvf.com/content/CVPR2026/html/Ma_DriveCombo_Benchmarking_Compositional_Traffic_Rule_Reasoning_in_Autonomous_Driving_CVPR_2026_paper.html", news["DriveCombo"]
      assert_equal "https://doi.org/10.1109/ICRA57385.2026.11696336", news["UMPE"]
      assert_equal "https://doi.org/10.1109/IROS60139.2025.11247498", news["Delving into Uncertainty"]
      assert_equal "https://doi.org/10.1109/ICRA55743.2025.11127684", news["Chameleon"]
      neolix_card = page.at_css("a.experience-card[href='#{NEOLIX}']")
      refute_nil neolix_card
      assert_equal "Neolix", neolix_card.at_css("strong").text
      assert_equal "/images/logo/neolix-logo.png", neolix_card.at_css("img")["src"]
      hyper = page.css(".publication-card").find { |card| card.at_css('img[alt="Hyper"]') }
      links = hyper.css("a").to_h { |link| [link.text, link["href"]] }
      assert_equal "https://github.com/Ethan-Zheng136/Hyper-2", links["[code]"]
      assert_equal "https://arxiv.org/abs/2608.22238", links["[arxiv]"]

      papers = {
        "Does It Appear Less AI-Generated? Using Flow Matching to Test Detectors Across a Continuum of Rewrite Strengths" => ["2605.00924", "DIAL"],
        "Composable Driving Style for End-to-End Autonomous Driving" => ["2610.14802", "Drive-Yourself"]
      }
      papers.each do |title, (arxiv_id, repo)|
        card = page.css(".publication-card").find { |item| item.at_css("strong").text == title }
        refute_nil card, "Missing publication: #{title}"
        assert_equal "ACL 2027 submission", card.at_css("b i").text.tr("\u00a0", " ").strip if repo == "DIAL"
        links = card.css("a").to_h { |link| [link.text, link["href"]] }
        assert_equal "https://arxiv.org/abs/#{arxiv_id}", links["[arxiv]"]
        assert_equal "https://github.com/Ethan-Zheng136/#{repo}", links["[code]"]
      end
    end
  end
end
