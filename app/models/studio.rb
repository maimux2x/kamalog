class Studio < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :clays,       dependent: :destroy
  has_many :glazes,      dependent: :destroy
  has_many :step_kinds,  dependent: :destroy

  has_many :last_seen_users, class_name: 'User', dependent: :nullify, foreign_key: :last_seen_studio_id, inverse_of: :last_seen_studio

  has_many :users, through: :memberships

  has_many :pieces, through: :memberships

  def invitation_enabled?
    !!invitation_token
  end

  def last_admin?(user)
    admins = memberships.admin.limit(2).extract_associated(:user)

    return false unless admins.length == 1

    admins.first == user
  end
end
