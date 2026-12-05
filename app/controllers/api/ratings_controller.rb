module Api
  class RatingsController < BaseController
    # PUT /api/ratings/:illustration_id  { level: 1..3, card: { name, artist, … } }
    def update
      rating = current_user.ratings.find_or_initialize_by(illustration_id: params[:illustration_id])
      rating.level = params[:level].to_i
      card = params.fetch(:card, {}).permit(:id, :name, :artist, :set, :year, :art, :normal, :large, :uri)
      rating.assign_attributes(
        scryfall_id: card[:id], name: card[:name], artist: card[:artist], set_name: card[:set],
        year: card[:year], art_url: card[:art], normal_url: card[:normal], large_url: card[:large],
        scryfall_uri: card[:uri]
      ) if card.present?
      if rating.save
        current_user.mark_seen!([ rating.illustration_id ])
        render json: rating.as_card
      else
        render json: { errors: rating.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      current_user.ratings.where(illustration_id: params[:illustration_id]).destroy_all
      head :no_content
    end

    # PUT /api/ratings/:illustration_id/labels  { names: [...] }
    # Replaces the labels of one of my favorites, creating unknown labels on the fly.
    def labels
      rating = current_user.ratings.find_by!(illustration_id: params[:illustration_id])
      rating.labels = Label.find_or_create_all(Array(params[:names]), user: current_user)
      render json: rating.reload.as_card
    rescue ActiveRecord::RecordNotFound
      head :not_found
    rescue ActiveRecord::RecordInvalid => e
      render json: { error: e.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
    end
  end
end
