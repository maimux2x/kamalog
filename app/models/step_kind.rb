class StepKind < ApplicationRecord
  has_many :steps, dependent: :destroy, foreign_key: :kind_id, inverse_of: :kind

  belongs_to :studio

  positioned on: :studio
end
