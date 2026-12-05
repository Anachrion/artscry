class User < ApplicationRecord
  USERNAME_FORMAT = /\A[a-zA-Z0-9_-]{3,20}\z/

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :labels, dependent: :nullify
  has_many :seen_illustrations, dependent: :delete_all
  has_many :ratings, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :username, with: ->(u) { u.strip.presence }

  validates :email_address, presence: true, uniqueness: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true
  # Accounts created before usernames existed may not have one yet,
  # but new accounts and anyone sharing their favorites need it.
  validates :username, presence: true, on: :create
  validates :username, presence: { message: "is needed to share your favorites" }, if: :share_favorites?
  validates :username, allow_nil: true, uniqueness: { case_sensitive: false },
    format: { with: USERNAME_FORMAT, message: "must be 3 to 20 letters, digits, - or _" }

  scope :sharing, -> { where(share_favorites: true).where.not(username: nil) }

  def self.find_sharing!(username)
    sharing.find_by!("lower(username) = ?", username.to_s.downcase)
  end

  # Marks illustrations as seen in a single query, skipping duplicates.
  def mark_seen!(illustration_ids)
    ids = Array(illustration_ids).map(&:to_s).reject(&:blank?).uniq.first(500)
    return 0 if ids.empty?
    now = Time.current
    SeenIllustration.insert_all(
      ids.map { |i| { user_id: id, illustration_id: i, created_at: now } },
      unique_by: %i[user_id illustration_id]
    )
    ids.size
  end
end
