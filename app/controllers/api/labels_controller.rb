module Api
  class LabelsController < BaseController
    # GET /api/labels
    # Every label, with how many favorites carry it across all users.
    def index
      counts = RatingLabel.group(:label_id).count
      labels = Label.order(:name).map { |l| { name: l.name, count: counts.fetch(l.id, 0) } }
      render json: labels
    end
  end
end
