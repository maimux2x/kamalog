class My::CompletionsController < ApplicationController
  def new
    @piece = find_piece

    photos = @piece.photos.where(id: params[:photo_ids])

    if cover_photos = piece_params[:cover_photos_attributes]&.values
      photo_id_to_position = cover_photos.map { it.values_at(:photo_id, :position).map(&:to_i) }.to_h

      photos = photos.sort_by { photo_id_to_position[it.id] || photos.map(&:position).max + 1 }
    end

    photos.each.with_index 1 do |photo, i|
      @piece.cover_photos.new photo:, position: i
    end
  end

  def create
    @piece = find_piece

    if @piece.update(piece_params)
      redirect_to studio_my_piece_path(current_studio, @piece), status: :see_other, notice: '作品を完成品にしました。'
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def piece_params
    params.fetch(:piece, {}).permit(
      :description,

      cover_photos_attributes: [[
        :id,
        :photo_id,
        :caption,
        :position,
        :_destroy
      ]]
    )
  end

  def find_piece
    current_membership.pieces.find(params[:piece_id])
  end
end
