# Normalize source images before Jekyll copies them to the local site output.
# GitHub Pages does not run custom plugins, so committed images should already
# be normalized by running the local Jekyll build before committing them.
Jekyll::Hooks.register :site, :post_read do |_site|
  next unless RUBY_PLATFORM.include?("darwin")

  converter = File.expand_path("../scripts/convert-images-to-srgb.sh", __dir__)
  unless system(converter)
    raise "Image conversion failed. Check that macOS sips and its sRGB profile are available."
  end
end
