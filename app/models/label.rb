class Label < ApplicationRecord
  MAX_LENGTH = 30

  belongs_to :user, optional: true
  has_many :rating_labels, dependent: :delete_all

  normalizes :name, with: ->(n) { n.to_s.squish }

  validates :name, presence: true, length: { maximum: MAX_LENGTH },
    uniqueness: { case_sensitive: false }

  def self.named(name)
    find_by("lower(name) = ?", name.to_s.squish.downcase)
  end

  # Finds each label by name (ignoring case) and creates the missing ones.
  def self.find_or_create_all(names, user:)
    names.map { |n| n.to_s.squish }.reject(&:blank?).uniq(&:downcase).first(20).map do |n|
      named(n) || create!(name: n, user: user)
    rescue ActiveRecord::RecordNotUnique
      named(n)
    end
  end
end
