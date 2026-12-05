module Api
  # Favorites that other users chose to share, identified by username only.
  class CollectionsController < BaseController
    # GET /api/collections
    def index
      users = User.sharing.where.not(id: current_user.id)
      counts = Rating.where(user_id: users.select(:id)).group(:user_id).count
      list = users.filter_map do |u|
        n = counts.fetch(u.id, 0)
        { username: u.username, count: n } if n.positive?
      end
      render json: list.sort_by { |c| c[:username].downcase }
    end

    # GET /api/collections/:username
    def show
      user = User.find_sharing!(params[:username])
      render json: user.ratings.includes(:labels).order(updated_at: :desc).map(&:as_card)
    rescue ActiveRecord::RecordNotFound
      head :not_found
    end
  end
end
