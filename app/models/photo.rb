class Photo < ApplicationRecord
  belongs_to :log

  has_one_attached :file

  has_many :cover_photos, dependent: :destroy

  validates :file, attached: true

  positioned on: :log
end
