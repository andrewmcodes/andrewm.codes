require "minitest_helper"
require_relative "../plugins/og_helper"

# Bridgetown auto-defines this namespace when it loads plugins/builders/*; we
# create it explicitly for the standalone unit test path so we can require the
# builder file without a full site boot.
module Builders; end
require_relative "../plugins/site_builder"
require_relative "../plugins/builders/search_index"
require_relative "../plugins/builders/imagekit"
require_relative "../plugins/builders/helpers"

# Plain Minitest tests for pure builder logic — no Bridgetown::Test, no site
# build. Fast feedback for the regex/string handling that's easy to get wrong.
class TestBuilders < Minitest::Test
  Resource = Struct.new(:relative_url, :relative_path, :data)
  ResourceData = Struct.new(:permalink)

  # -------- Helpers.font_preload_paths --------

  def test_font_preload_paths_picks_only_latin_geist_files
    manifest = {
      "javascript/index.js" => "index.ABC.js",
      "node_modules/.../geist-latin-wght-normal.woff2" => "geist-latin-wght-normal-T72VVCUW.woff2",
      "node_modules/.../geist-latin-ext-wght-normal.woff2" => "geist-latin-ext-wght-normal-XEQ56JUF.woff2",
      "node_modules/.../geist-mono-latin-wght-normal.woff2" => "geist-mono-latin-wght-normal-CJNQKXUG.woff2",
      "node_modules/.../geist-mono-cyrillic-wght-normal.woff2" => "geist-mono-cyrillic-wght-normal-GOIAQAGU.woff2"
    }

    assert_equal [
      "/_bridgetown/static/geist-latin-wght-normal-T72VVCUW.woff2",
      "/_bridgetown/static/geist-mono-latin-wght-normal-CJNQKXUG.woff2"
    ], Builders::Helpers.font_preload_paths(manifest)
  end

  def test_font_preload_paths_is_empty_without_a_manifest
    assert_equal [], Builders::Helpers.font_preload_paths(nil)
  end

  # -------- OgHelper.slug --------

  def test_og_helper_slug_index_for_root
    resource = Resource.new("/", "src/index.erb", ResourceData.new(permalink: nil))
    assert_equal "index", OgHelper.slug(resource)
  end

  def test_og_helper_slug_strips_date_prefix_from_post_basename
    resource = Resource.new(
      "/p/my-post/",
      "_posts/blog/2024-05-10-my-post.md",
      ResourceData.new(permalink: nil)
    )
    assert_equal "my-post", OgHelper.slug(resource)
  end

  def test_og_helper_slug_uses_basename_without_date
    resource = Resource.new(
      "/about/",
      "_pages/about.md",
      ResourceData.new(permalink: nil)
    )
    assert_equal "about", OgHelper.slug(resource)
  end

  def test_og_helper_slug_flattens_permalink_slashes
    resource = Resource.new(
      "/cfps/perfectionism/",
      "_cfps/perfectionism.md",
      ResourceData.new(permalink: "/cfps/perfectionism/")
    )
    assert_equal "cfps-perfectionism", OgHelper.slug(resource)
  end

  def test_og_helper_slug_handles_unrooted_permalink
    resource = Resource.new(
      "/foo/bar/",
      "_pages/whatever.md",
      ResourceData.new(permalink: "foo/bar")
    )
    assert_equal "foo-bar", OgHelper.slug(resource)
  end

  # -------- Builders::SearchIndex#external_url --------

  def test_search_index_external_url_returns_fallback_for_empty
    assert_equal "/projects/", builder.send(:external_url, "", fallback: "/projects/")
    assert_equal "/projects/", builder.send(:external_url, nil, fallback: "/projects/")
    assert_equal "/projects/", builder.send(:external_url, "#", fallback: "/projects/")
  end

  def test_search_index_external_url_prefixes_https_for_bare_www
    assert_equal(
      "https://www.example.com/talk",
      builder.send(:external_url, "www.example.com/talk", fallback: "/speaking/")
    )
  end

  def test_search_index_external_url_prefixes_https_for_bare_youtube
    assert_equal(
      "https://youtube.com/watch?v=abc",
      builder.send(:external_url, "youtube.com/watch?v=abc", fallback: "/speaking/")
    )
  end

  def test_search_index_external_url_passes_through_http_urls
    assert_equal(
      "https://github.com/andrewmcodes",
      builder.send(:external_url, "https://github.com/andrewmcodes", fallback: "/")
    )
  end

  # -------- Builders::Imagekit.url --------

  IMAGEKIT_CONFIG = {
    url_endpoint: "https://ik.imagekit.io/z7cjas4rs",
    presets: {small: {w: 400}, medium: {w: 800}, large: {w: 1200}}
  }.freeze

  def test_imagekit_url_applies_preset_width_transform
    assert_equal(
      "https://ik.imagekit.io/z7cjas4rs/posts/demo/shot.png?tr=w-800",
      Builders::Imagekit.url(IMAGEKIT_CONFIG, "posts/demo/shot.png", :medium)
    )
  end

  def test_imagekit_url_without_preset_is_untransformed
    assert_equal(
      "https://ik.imagekit.io/z7cjas4rs/posts/demo/shot.png",
      Builders::Imagekit.url(IMAGEKIT_CONFIG, "posts/demo/shot.png")
    )
  end

  def test_imagekit_url_strips_leading_slash_from_path
    assert_equal(
      "https://ik.imagekit.io/z7cjas4rs/posts/demo/shot.png",
      Builders::Imagekit.url(IMAGEKIT_CONFIG, "/posts/demo/shot.png")
    )
  end

  def test_imagekit_url_accepts_raw_transform_options
    assert_equal(
      "https://ik.imagekit.io/z7cjas4rs/posts/demo/shot.png?tr=w-48",
      Builders::Imagekit.url(IMAGEKIT_CONFIG, "posts/demo/shot.png", w: 48)
    )
  end

  def test_imagekit_url_ignores_unknown_preset
    assert_equal(
      "https://ik.imagekit.io/z7cjas4rs/posts/demo/shot.png",
      Builders::Imagekit.url(IMAGEKIT_CONFIG, "posts/demo/shot.png", :nonexistent)
    )
  end

  private

  def builder
    @builder ||= Builders::SearchIndex.allocate
  end
end
