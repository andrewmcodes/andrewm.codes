# Markdown-authored content images render as bare <img> (kramdown adds no
# loading/decoding hints). Add them post-render: decode async on every content
# image, and lazy-load all but the first so the likely LCP image isn't deferred.
#
# ImageKit images also get intrinsic width/height (from
# src/_data/image_dimensions.json) so they reserve space before loading, and a
# width-based srcset so phones and high-density screens each fetch a fitting
# size. SIZES mirrors the prose column: 608px wide, or the viewport minus its
# 24px gutters below that.
class Builders::Inspectors::Images < SiteBuilder
  WIDTHS = [400, 800, 1200, 1600].freeze
  SIZES = "(min-width: 656px) 608px, calc(100vw - 48px)".freeze

  def build
    return if Bridgetown.env.development?

    inspect_html do |document|
      document.query_selector_all("main img").each_with_index do |img, index|
        img[:decoding] = "async" unless img[:decoding]
        img[:loading] = "lazy" unless index.zero? || img[:loading]
        size_imagekit_image(img)
      rescue
        warn "Skipped problematic image: #{img}"
      end
    end
  end

  private

  def size_imagekit_image(img)
    return if img[:srcset] || img[:width]

    path, width = imagekit_source(img[:src].to_s)
    original = path && site.data.image_dimensions&.[](path)
    return unless original

    natural_width = original["width"]
    display_width = [width || natural_width, natural_width].min
    img[:width] = display_width.to_s
    img[:height] = (original["height"] * display_width.fdiv(natural_width)).round.to_s
    img[:srcset] = srcset(path, natural_width)
    img[:sizes] = SIZES
  end

  def imagekit_source(src)
    endpoint = "#{site.config.imagekit[:url_endpoint].chomp("/")}/"
    return unless src.start_with?(endpoint)

    path, query = src.delete_prefix(endpoint).split("?", 2)
    transforms = query.to_s.delete_prefix("tr=").split(",")
    return unless transforms.all? { |transform| transform.match?(/\Aw-\d+\z/) }

    [path, transforms.first&.delete_prefix("w-")&.to_i]
  end

  def srcset(path, natural_width)
    widths = WIDTHS.select { |width| width < natural_width } + [natural_width]
    widths.map { |width| "#{Builders::Imagekit.url(site.config.imagekit, path, w: width)} #{width}w" }.join(", ")
  end
end
