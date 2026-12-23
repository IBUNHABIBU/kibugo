SitemapGenerator::Sitemap.default_host = "https://pagae.com/"

SitemapGenerator::Sitemap.create do
  add "/", changefreq: "daily", priority: 1.0
  add "/repairs", changefreq: "weekly"
  Activity.find_each do |tour|
    add travel_tour_path(tour), lastmod: tour.updated_at
  end
end
