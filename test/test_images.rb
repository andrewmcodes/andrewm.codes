require "minitest_helper"

ENDPOINT = "https://ik.imagekit.io/z7cjas4rs".freeze

class TestImages < Bridgetown::Test
  describe "post images" do
    it "serves content images from the configured ImageKit endpoint" do
      html get "/p/rails-coverage-tools-codefactor/"
      sources = document.query_selector_all("img").map { |img| img["src"] }
      remote = sources.reject { |src| src.start_with?("/") }

      expect(remote).wont_be_empty
      expect(remote.all? { |src| src.start_with?(ENDPOINT) }).must_equal true
    end

    it "renders the Image component's iid through the same helper" do
      html get "/p/twitter-avatar/"
      figure = document.query_selector_all("img").find { |img| img["src"].to_s.include?("blackmagic") }

      expect(figure).wont_be_nil
      expect(figure["src"]).must_include "#{ENDPOINT}/posts/twitter-avatar/"
    end

    it "keeps the first content image eager despite shell images" do
      html get "/p/rails-coverage-tools-codefactor/"
      shell_avatar = document.query_selector("img")
      first_content_image = document.query_selector("main img")

      expect(shell_avatar["src"]).must_equal "/images/main-avatar-56.266c347e.webp"
      expect(shell_avatar["loading"]).must_equal "eager"
      expect(shell_avatar["fetchpriority"]).must_equal "high"
      expect(shell_avatar["decoding"]).must_equal "sync"
      expect(first_content_image).wont_be_nil
      expect(first_content_image["loading"]).must_be_nil
      expect(first_content_image["decoding"]).must_equal "async"
    end

    it "serves responsive WebP avatars with intrinsic dimensions" do
      html get "/about/"
      avatar = document.query_selector("main img[src*='main-avatar']")

      expect(avatar["src"]).must_equal "/images/main-avatar-112.a70aa686.webp"
      expect(avatar["srcset"]).must_include "/images/main-avatar-224.214c61e3.webp 224w"
      expect(avatar["sizes"]).must_equal "112px"
      expect(avatar["width"]).must_equal "112"
      expect(avatar["height"]).must_equal "112"
    end

    it "serves responsive WebP podcast covers" do
      html get "/speaking/"
      cover = document.query_selector("main img[src*='/podcasts/']")

      expect(cover["src"]).must_equal "#{ENDPOINT}/podcasts/remote-ruby.jpg?tr=w-48"
      expect(cover["srcset"]).must_equal(
        "#{ENDPOINT}/podcasts/remote-ruby.jpg?tr=w-48 48w, " \
          "#{ENDPOINT}/podcasts/remote-ruby.jpg?tr=w-96 96w"
      )
      expect(cover["sizes"]).must_equal "48px"
      expect(cover["width"]).must_equal "48"
      expect(cover["height"]).must_equal "48"
    end

    it "sizes ImageKit images from the recorded dimensions" do
      html get "/p/rails-coverage-tools-codefactor/"
      image = document.query_selector("main img[src*='codefactor-landing-page-1']")
      base = "#{ENDPOINT}/posts/rails-coverage-tools-codefactor/codefactor-landing-page-1.jpg"

      expect(image["width"]).must_equal "800"
      expect(image["height"]).must_equal "384"
      expect(image["srcset"]).must_equal(
        "#{base}?tr=w-400 400w, #{base}?tr=w-800 800w, #{base}?tr=w-1200 1200w, #{base}?tr=w-1241 1241w"
      )
      expect(image["sizes"]).must_equal "(min-width: 656px) 608px, calc(100vw - 48px)"
    end

    it "gives every ImageKit post image dimensions and a srcset" do
      destination = File.expand_path("../output", __dir__)
      unsized = Dir.glob(File.join(destination, "p/**/index.html")).flat_map do |file|
        Nokolexbor::HTML(File.read(file)).css("main img").filter_map do |img|
          img["src"] if img["src"].to_s.start_with?(ENDPOINT) && !(img["width"] && img["height"] && img["srcset"])
        end
      end

      expect(unsized).must_equal []
    end

    it "describes post images instead of naming their files" do
      destination = File.expand_path("../output", __dir__)
      filename_alts = Dir.glob(File.join(destination, "p/**/index.html")).flat_map do |file|
        Nokolexbor::HTML(File.read(file)).css("main img").filter_map do |img|
          alt = img["alt"].to_s
          alt if alt.match?(/\A\w+(_\w+)+\z/) || alt.casecmp?("alt text")
        end
      end

      expect(filename_alts).must_equal []
    end

    # The migration's whole point: no post should depend on an image host we no
    # longer control. Both of these were also outside the img-src CSP allowlist.
    it "references no Cloudinary or dev.to images anywhere in the build" do
      destination = File.expand_path("../output", __dir__)
      offenders = Dir.glob(File.join(destination, "**/*.html")).select do |file|
        File.read(file).match?(/res\.cloudinary\.com|dev-to-uploads\.s3\.amazonaws\.com/)
      end

      expect(offenders.map { |f| f.delete_prefix("#{destination}/") }).must_equal []
    end
  end
end
