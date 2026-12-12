require "minitest_helper"

class TestHomepage < Bridgetown::Test
  describe "/" do
    before { html get "/" }

    it "renders the hero with the author name" do
      h1 = document.query_selector("h1")
      expect(h1.text.strip).must_include "Andrew Mason"
    end

    it "preloads the Latin Geist fonts that the stylesheet uses" do
      preloads = document.query_selector_all("link[rel='preload'][as='font']")
      stylesheet = File.read(Dir.glob(File.expand_path("../output/_bridgetown/static/index.*.css", __dir__)).first)

      expect(preloads.length).must_equal 2
      preloads.each do |link|
        expect(link["type"]).must_equal "font/woff2"
        expect(link.attributes.key?("crossorigin")).must_equal true
        expect(stylesheet).must_include File.basename(link["href"])
      end
    end

    it "links to /posts/" do
      hrefs = document.query_selector_all("a").map { |a| a["href"] }
      expect(hrefs).must_include "/posts/"
    end

    it "renders the source list with the lockup and the primary views" do
      nav = document.query_selector("nav[aria-label='Primary']").inner_html
      expect(nav).must_include "Andrew Mason"
      expect(nav).must_include "Writing"
      expect(nav).must_include "Projects"
    end

    it "marks the current view in the source list" do
      current = document.query_selector("nav[aria-label='Primary'] a[aria-current='page']")
      expect(current).wont_be_nil
      expect(current["href"]).must_equal "/"
    end

    it "sets section labels in sentence case, like the nav" do
      labels = document.query_selector_all("main section > div > div > a, main section > div > div > h2")
        .map { |n| n.text.strip.split("\n").first.to_s.strip }
        .reject(&:empty?)

      expect(labels).wont_be_empty
      expect(labels.reject { |l| l[0] == l[0].upcase }).must_equal []
    end

    it "includes seo meta tags" do
      expect(document.query_selector("meta[property='og:title']")).wont_be_nil
      expect(document.query_selector("link[rel='canonical']")).wont_be_nil
    end

    it "includes Atom + JSON feed alternates" do
      types = document.query_selector_all("link[rel='alternate']").map { |l| l["type"] }
      expect(types).must_include "application/atom+xml"
      expect(types).must_include "application/feed+json"
    end

    it "includes a skip-to-content link before the topbar" do
      first_focusable = document.query_selector("body a")
      expect(first_focusable.text.strip).must_equal "Skip to content"
      expect(first_focusable["href"]).must_equal "#main"
    end

    it "has main element with id=main for the skip link target" do
      expect(document.query_selector("main#main")).wont_be_nil
    end

    it "exposes the mobile navigation as a labelled modal dialog" do
      menu = document.query_selector("#mobile-menu")

      expect(menu["role"]).must_equal "dialog"
      expect(menu["aria-modal"]).must_equal "true"
      expect(menu["aria-label"]).must_equal "Site navigation"
      expect(menu.key?("inert")).must_equal true
    end
  end
end
