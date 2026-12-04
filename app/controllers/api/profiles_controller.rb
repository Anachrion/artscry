module Api
  class ProfilesController < BaseController
    # GET /api/profile
    def show
      render json: profile_json
    end

    # PATCH /api/profile  { username, share }
    def update
      attrs = {}
      attrs[:username] = params[:username] if params.key?(:username)
      attrs[:share_favorites] = ActiveModel::Type::Boolean.new.cast(params[:share]) if params.key?(:share)
      if current_user.update(attrs)
        render json: profile_json
      else
        render json: { error: current_user.errors.full_messages.to_sentence }, status: :unprocessable_entity
      end
    end

    private

    def profile_json
      { username: current_user.username, share: current_user.share_favorites }
    end
  end
end
