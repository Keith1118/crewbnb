# Landing pages for "contractor accommodation in <town>" — see Town.
class TownsController < ApplicationController
  def show
    @town = Town.find(params[:id])
    @properties = @town.properties.with_attached_images.includes(:reviews).order(:price_per_night, :id).to_a
    raise ActiveRecord::RecordNotFound, "No listings in #{@town.name}" if @properties.empty?

    @other_towns = Town.with_listings - [ @town ]
  end

  # "Accommodation for contractors dublin" is the query with the most
  # impressions, and no town page answers it: none of our places are in
  # Dublin. This page says so, and shows how far each town is from the
  # parts of Dublin where crews actually work.
  def dublin
    @towns = Town.with_listings
    raise ActiveRecord::RecordNotFound, "No listings near Dublin" if @towns.empty?

    properties = Property.published.with_attached_images.includes(:reviews).order(:price_per_night, :id).to_a
    @properties_by_town = @towns.to_h do |town|
      [ town, properties.select { |p| Town.for_city(p.city) == town } ]
    end
  end
end
