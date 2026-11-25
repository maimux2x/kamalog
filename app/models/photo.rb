class Photo < ApplicationRecord
  belongs_to :log

  has_one_attached :file

  has_many :cover_photos, dependent: :restrict_with_exception

  validates :file, attached: true

  positioned on: :log
end
